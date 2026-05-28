module.exports = {
  darkMode: 'class', // Enable class-based dark mode for logo switching
  content: [
    './app/views/**/*.html.erb',
    './app/helpers/**/*.rb',
    './app/assets/stylesheets/**/*.css',
    './app/javascript/**/*.js',
  ],
  theme: {
    extend: {
      colors: {
        'light-gray': '#cccccc',
        'primary-link': '#72c02c',
        'med-border': 'grey',
        'light-border': '#cccccc',
        'background': '#e8e8e8',
      },
      fontFamily: {
        'sans': ['Rubik', 'Lucida', 'Verdana', 'sans-serif'],
      },
    },
  },
  plugins: [
    require('daisyui'),
  ],
  daisyui: {
    themes: [
      {
        thingspaces: {
          "primary": "#4F46E5", // Indigo/Blue color matching Scalo template
          "secondary": "#10B981",
          "accent": "#F59E0B",
          "neutral": "#1F2937",
          "base-100": "#FFFFFF",
          "base-200": "#F3F4F6",
          "base-300": "#E5E7EB",
          "info": "#3ABFF8",
          "success": "#36D399",
          "warning": "#FBBD23",
          "error": "#F87272",
        },
        development: {
          "primary": "#F97316", // Orange - highly visible for development
          "secondary": "#FB923C",
          "accent": "#FDBA74",
          "neutral": "#1F2937",
          "base-100": "#FFF7ED", // Slightly orange-tinted background
          "base-200": "#FFEDD5",
          "base-300": "#FED7AA",
          "info": "#3ABFF8",
          "success": "#36D399",
          "warning": "#FBBF24",
          "error": "#F87272",
        },
        "development-dark": {
          "primary": "#F97316", // Orange - highly visible for development
          "secondary": "#FB923C",
          "accent": "#FDBA74",
          "neutral": "#292524", // Slightly warmer dark
          "base-100": "#1C1917", // Warmer dark background
          "base-200": "#292524",
          "base-300": "#44403C",
          "info": "#3ABFF8",
          "success": "#36D399",
          "warning": "#FBBF24",
          "error": "#F87272",
        },
      },
      "dark",
      "light",
    ],
    darkTheme: "dark",
    logs: true,
  },
};