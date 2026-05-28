# frozen_string_literal: true

namespace :version do
  VERSION_FILE = Rails.root.join("VERSION")

  desc "Display current version"
  task :current do
    puts ThingSpaces::Application.version_info.to_yaml
  end

  desc "Bump build version (0.1.0.1 -> 0.1.0.2)"
  task :bump_build do
    bump_version(:build)
  end

  desc "Bump patch version (0.1.0.1 -> 0.1.1.0)"
  task :bump_patch do
    bump_version(:patch)
  end

  desc "Bump minor version (0.1.0.1 -> 0.2.0.0)"
  task :bump_minor do
    bump_version(:minor)
  end

  desc "Bump major version (0.1.0.1 -> 1.0.0.0)"
  task :bump_major do
    bump_version(:major)
  end

  desc "Set version to a specific value (e.g., rake version:set[1.2.3.4])"
  task :set, [ :new_version ] do |_t, args|
    unless args[:new_version]
      puts "❌ Error: Version number required"
      puts "Usage: rake version:set[1.2.3.4]"
      exit 1
    end

    unless args[:new_version].match?(/^\d+\.\d+\.\d+\.\d+$/)
      puts "❌ Error: Invalid version format"
      puts "Expected format: MAJOR.MINOR.PATCH.BUILD (e.g., 1.2.3.4)"
      exit 1
    end

    write_version(args[:new_version])
    puts "✅ Version set to #{args[:new_version]}"
  end

  desc "Create git tag for current version"
  task :tag do
    version = read_version
    tag_name = "v#{version}"

    # Check if tag already exists
    if system("git rev-parse #{tag_name} >/dev/null 2>&1")
      puts "⚠️  Tag #{tag_name} already exists"
      exit 1
    end

    # Create annotated tag
    system("git tag -a #{tag_name} -m 'Release #{version}'")
    puts "✅ Created git tag: #{tag_name}"
    puts "💡 Push with: git push origin #{tag_name}"
  end

  private

  def bump_version(type)
    current = read_version
    major, minor, patch, build = current.split(".").map(&:to_i)

    case type
    when :major
      major += 1
      minor = 0
      patch = 0
      build = 0
    when :minor
      minor += 1
      patch = 0
      build = 0
    when :patch
      patch += 1
      build = 0
    when :build
      build += 1
    end

    new_version = "#{major}.#{minor}.#{patch}.#{build}"
    write_version(new_version)

    puts "✅ Version bumped: #{current} → #{new_version}"
    new_version
  end

  def read_version
    VERSION_FILE.read.strip
  end

  def write_version(version)
    VERSION_FILE.write(version)
  end
end

# Convenience aliases
task "version" => "version:current"
task "bump" => "version:bump_build"  # Auto-increment build number by default
