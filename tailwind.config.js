// Builds css/tailwind.css (the site no longer loads Tailwind from the CDN at runtime).
// After adding or changing Tailwind classes in any page, rebuild with:
//   npx -y tailwindcss@3.4.17 -i css/tailwind.input.css -o css/tailwind.css --minify
module.exports = {
  darkMode: 'class',
  content: ['./*.html', './js/**/*.js'],
  theme: { extend: {} },
  plugins: [],
};
