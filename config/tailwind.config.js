const defaultTheme = require("tailwindcss/defaultTheme");

module.exports = {
    important: true,
    content: [
        "./public/*.html",
        "./app/helpers/**/*.rb",
        "./app/javascript/**/*.js",
        "./app/views/**/*.{erb,haml,html,slim}",
    ],
    theme: {
        // Bulma's .container widths: centred, 960px content at 1024px, 1152px at 1216px, 1344px at 1408px.
        container: {
            center: true,
            padding: { lg: "2rem" },
            screens: { lg: "1024px", xl: "1216px", "2xl": "1408px" },
        },
        extend: {
            colors: {
                primary: {
                    DEFAULT: "#35BB78",
                    dark: "#32b171",
                    light: "#eef9f4",
                    darker: "#26875a",
                },
                danger: "#f14668",
            },
            fontFamily: {
                sans: ["Inter var", ...defaultTheme.fontFamily.sans],
            },
        },
    },
    plugins: [
        require("@tailwindcss/forms"),
        require("@tailwindcss/aspect-ratio"),
        require("@tailwindcss/typography"),
        require("@tailwindcss/container-queries"),
    ],
};
