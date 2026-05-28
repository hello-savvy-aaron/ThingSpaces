namespace :css do
  desc "Build Tailwind CSS with DaisyUI components"
  task :build do
    puts "Building Tailwind CSS..."
    system("yarn build") || abort("CSS build failed!")
    puts "✓ CSS built successfully"
  end

  desc "Watch Tailwind CSS for changes (development)"
  task :watch do
    puts "Watching Tailwind CSS for changes..."
    system("yarn watch")
  end

  desc "Clean built CSS files"
  task :clean do
    puts "Cleaning built CSS files..."
    FileUtils.rm_f("app/assets/builds/tailwind.css")
    FileUtils.rm_rf(Dir.glob("public/assets/tailwind-*.css"))
    FileUtils.rm_rf(Dir.glob("public/assets/application.tailwind-*.css"))
    puts "✓ CSS files cleaned"
  end
end

# Hook into Rails asset precompilation
# This ensures CSS is built before assets are precompiled
if Rake::Task.task_defined?("assets:precompile")
  Rake::Task["assets:precompile"].enhance([ "css:build" ])
end
