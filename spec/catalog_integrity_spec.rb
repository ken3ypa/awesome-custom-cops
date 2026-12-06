# frozen_string_literal: true

require "pathname"
require "yaml"

RSpec.describe "Catalog integrity" do
  let(:root) { Pathname.new(__dir__).parent }
  let(:root_readme) { root.join("README.md").read }
  let(:skill_catalog) { root.join("skills/adopt-custom-cop/references/catalog.md").read }

  let(:recipe_dirs) do
    root.glob("recipes/*/*").select(&:directory?).sort
  end

  it "ensures every recipe directory has README.md, cop.rb, and cop_spec.rb" do
    expect(recipe_dirs).not_to be_empty

    recipe_dirs.each do |dir|
      %w[README.md cop.rb cop_spec.rb].each do |file|
        expect(dir.join(file)).to exist, "Expected #{dir.relative_path_from(root)}/#{file} to exist"
      end
    end
  end

  it "ensures every recipe is listed in root README, category README, and the adopt-custom-cop skill catalog" do
    recipe_dirs.each do |dir|
      rel = dir.relative_path_from(root).to_s
      category_readme = dir.parent.join("README.md").read
      recipe_name = dir.basename.to_s

      expect(root_readme).to include("#{rel}/"), "Missing #{rel}/ in root README.md"
      expect(category_readme).to include("#{recipe_name}/"),
                                 "Missing #{recipe_name}/ in #{dir.parent.relative_path_from(root)}/README.md"
      expect(skill_catalog).to include("`#{recipe_name}`"),
                               "Missing `#{recipe_name}` in skills/adopt-custom-cop/references/catalog.md"
    end
  end

  it "ensures every Agent Skill has valid YAML frontmatter with name and description" do
    skill_files = root.glob("skills/*/SKILL.md").sort
    expect(skill_files).not_to be_empty

    skill_files.each do |path|
      content = path.read
      match = content.match(/\A---\n(.*?)\n---\n/m)
      expect(match).not_to be_nil, "Missing YAML frontmatter in #{path.relative_path_from(root)}"

      frontmatter = YAML.safe_load(match[1])
      expect(frontmatter["name"]).to eq(path.parent.basename.to_s)
      expect(frontmatter["description"]).to be_a(String).and(satisfy { |d| !d.strip.empty? })
    end
  end
end
