/*
===========================================================================

  Copyright (c) 2026 LandSandBoat Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#include "common/enum_traits.h"
#include "data/datasets/catalog.h"
#include "data/enums/zone.h"
#include "data/yaml/merge.h"

#include <glaze/glaze.hpp>

#include <exception>
#include <fmt/format.h>

#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>
#include <map>
#include <set>
#include <stdexcept>
#include <string>
#include <string_view>
#include <type_traits>
#include <utility>
#include <vector>

namespace xi::data::schema
{

namespace
{

using Object = glz::generic::object_t;

auto serializeSchema(glz::generic document, const std::string& id, const std::string_view title, const std::string_view description) -> std::string
{
    auto* root = document.get_if<Object>();
    if (!root)
    {
        throw std::runtime_error("Glaze generated a non-object schema");
    }

    const auto propertyEntry = root->find("properties");
    auto*      properties    = propertyEntry == root->end() ? nullptr : propertyEntry->second.get_if<Object>();
    if (!properties)
    {
        throw std::runtime_error("dataset schema has no properties");
    }

    // Per-zone files carry no codegen directives, so only re-point a meta block that exists.
    if (properties->contains("meta"))
    {
        properties->erase("meta");
        (*properties)["meta"]["$ref"] = "_meta.schema.json";
    }

    if (const auto definitions = root->find("$defs"); definitions != root->end())
    {
        if (auto* values = definitions->second.get_if<Object>())
        {
            values->erase("glz::skip");
        }
    }

    Object ordered;
    ordered["$schema"]     = "https://json-schema.org/draft/2020-12/schema";
    ordered["$id"]         = id;
    ordered["title"]       = title;
    ordered["description"] = description;
    for (auto& [key, value] : *root)
    {
        if (key != "$schema" && key != "$id" && key != "title" && key != "description")
        {
            ordered[key] = std::move(value);
        }
    }
    document.data = std::move(ordered);

    auto output = glz::write_json(document);
    if (!output)
    {
        throw std::runtime_error("Glaze could not serialize schema");
    }

    output->push_back('\n');
    return *output;
}

template <class T>
auto readSchema() -> glz::generic
{
    auto text = glz::write_json_schema<T, glz::opts{ .error_on_missing_keys = true }>();
    if (!text)
    {
        throw std::runtime_error("Glaze could not generate schema");
    }

    glz::generic document;
    if (const auto error = glz::read_json(document, *text))
    {
        throw std::runtime_error(glz::format_error(error, *text));
    }

    return document;
}

template <datasets::DatasetDefinition Dataset>
auto makeDatasetSchema() -> std::string
{
    return serializeSchema(readSchema<typename Dataset::YamlDocument>(),
                           std::string{ Dataset::kDataPath } + ".schema.json",
                           Dataset::kTitle,
                           Dataset::kDescription);
}

// An explicit module tree lets the offline verifier exercise the same merge
// as the server without changing the operator's active module selection.
struct VerificationInputs
{
    std::filesystem::path           Core;
    std::filesystem::path           Module;
    std::set<std::filesystem::path> Pending;

    auto load(const std::filesystem::path& path) -> std::string
    {
        std::vector<std::string> patches;
        if (!Module.empty())
        {
            const auto relative = path.lexically_relative(Core);
            if (Pending.erase(relative))
            {
                patches.push_back((Module / relative).string());
                std::cout << "applying " << relative.string() << '\n';
            }
        }
        return loadMergedYaml(path.string(), patches);
    }
};

template <datasets::DatasetDefinition Dataset>
void verifyOne(VerificationInputs& inputs)
{
    const auto path = inputs.Core / (std::string{ Dataset::kDataPath } + ".yaml");
    try
    {
        const auto records = Dataset::decode(inputs.load(path));
        std::cout << "verified " << path.string() << " (" << records.size() << " records)\n";
    }
    catch (const std::exception& error)
    {
        throw std::runtime_error(path.string() + ": " + error.what());
    }
}

auto readFile(const std::filesystem::path& path) -> std::string
{
    std::ifstream input(path, std::ios::binary);
    return { std::istreambuf_iterator<char>(input), std::istreambuf_iterator<char>() };
}

// Preserve the file timestamp when generated output is unchanged.
void publishOne(const std::filesystem::path& path, const std::string& content)
{
    if (std::filesystem::exists(path) && readFile(path) == content)
    {
        return;
    }

    std::ofstream output(path, std::ios::binary);
    if (!(output << content))
    {
        throw std::runtime_error("cannot write " + path.string());
    }

    std::cout << "wrote " << path.string() << '\n';
}

template <datasets::DatasetDefinition Dataset>
void verifyZone(VerificationInputs& inputs, const std::filesystem::path& zoneDirectory, std::map<std::string_view, uint32>& counts)
{
    const auto path = zoneDirectory / (std::string{ Dataset::kDataPath } + ".yaml");
    if (!std::filesystem::exists(path))
    {
        return;
    }

    try
    {
        const auto records = Dataset::decode(inputs.load(path));
        if constexpr (requires { Dataset::verifyZone(records, xi::ZoneId{}); })
        {
            Dataset::verifyZone(records, EnumTraits<xi::ZoneId>::fromName(zoneDirectory.filename().generic_string()));
        }

        ++counts[Dataset::kDataPath];
    }
    catch (const std::exception& error)
    {
        throw std::runtime_error(path.string() + ": " + error.what());
    }
}

void verifyData(VerificationInputs& inputs)
{
    datasets::Catalog::forEach([&]<class Dataset>(std::type_identity<Dataset>)
                               {
                                   verifyOne<Dataset>(inputs);
                               });

    const auto zonesDirectory = inputs.Core / "zones";
    if (!std::filesystem::is_directory(zonesDirectory))
    {
        return;
    }

    std::map<std::string_view, uint32> counts;
    uint32                             zones = 0;

    for (const auto& entry : std::filesystem::directory_iterator(zonesDirectory))
    {
        if (!entry.is_directory())
        {
            continue;
        }

        ++zones;
        datasets::ZoneCatalog::forEach(
            [&]<class Dataset>(std::type_identity<Dataset>)
            {
                verifyZone<Dataset>(inputs, entry.path(), counts);
            });
    }

    uint32      files = 0;
    std::string summary;
    for (const auto& [dataset, count] : counts)
    {
        files += count;
        if (!summary.empty())
        {
            summary += ", ";
        }

        summary += fmt::format("{} {}.yaml", count, dataset);
    }

    std::cout << fmt::format("verified {} files across {} zones ({})\n", files, zones, summary);
}

void publish(const std::filesystem::path& outputDirectory)
{
    std::filesystem::create_directories(outputDirectory);

    const auto publishSchema = [&]<class Dataset>(std::type_identity<Dataset>)
    {
        const auto path = outputDirectory / (std::string{ Dataset::kDataPath } + ".schema.json");
        publishOne(path, makeDatasetSchema<Dataset>());
    };

    datasets::Catalog::forEach(publishSchema);
    datasets::ZoneCatalog::forEach(publishSchema);
}

} // namespace

} // namespace xi::data::schema

auto main(int argc, char** argv) -> int
{
    std::filesystem::path outputDirectory{ "data/schemas" };
    std::filesystem::path dataDirectory{ "data" };
    std::filesystem::path moduleDirectory;
    bool                  verify = false;

    for (int i = 1; i < argc; ++i)
    {
        const std::string_view argument{ argv[i] };
        if (argument == "--verify-data")
        {
            verify = true;
        }
        else if (argument == "--module-data" && i + 1 < argc && moduleDirectory.empty())
        {
            moduleDirectory = argv[++i];
            if (moduleDirectory.empty())
            {
                std::cerr << "missing module data directory\n";
                return 2;
            }
            verify = true;
        }
        else if (argument == "--output" && i + 1 < argc)
        {
            outputDirectory = argv[++i];
        }
        else if (argument == "--data" && i + 1 < argc)
        {
            dataDirectory = argv[++i];
        }
        else
        {
            std::cerr << "usage: xi_data_schema [--verify-data] [--data DIR] [--module-data DIR] [--output DIR]\n";
            return 2;
        }
    }

    try
    {
        if (verify)
        {
            xi::data::schema::VerificationInputs inputs{ dataDirectory, moduleDirectory, {} };
            if (!moduleDirectory.empty())
            {
                for (const auto& entry : std::filesystem::recursive_directory_iterator(moduleDirectory))
                {
                    if (entry.is_regular_file() && entry.path().extension() == ".yaml")
                    {
                        inputs.Pending.insert(entry.path().lexically_relative(moduleDirectory));
                    }
                }
                if (inputs.Pending.empty())
                {
                    throw std::runtime_error("module has no YAML datasets");
                }
            }
            xi::data::schema::verifyData(inputs);
            if (!inputs.Pending.empty())
            {
                throw std::runtime_error("no matching core dataset for module file " + inputs.Pending.begin()->string());
            }
        }

        xi::data::schema::publish(outputDirectory);
        return 0;
    }
    catch (const std::exception& error)
    {
        std::cerr << "xi_data_schema: " << error.what() << '\n';
        return 1;
    }
}
