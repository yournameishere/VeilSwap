/** @type {import('tailwindcss').Config} */
module.exports = {
  content: [
    './src/pages/**/*.{js,ts,jsx,tsx,mdx}',
    './src/components/**/*.{js,ts,jsx,tsx,mdx}',
  ],
  theme: {
    extend: {
      colors: {
        veil: {
          50:  '#e6fcf9',
          100: '#b3f5ec',
          200: '#80eedf',
          300: '#4de7d2',
          400: '#1ae0c5',
          500: '#00d4aa',  // primary teal
          600: '#00a888',
          700: '#007c66',
          800: '#005044',
          900: '#002422',
        },
        dark: {
          50:  '#f0fdf9',
          100: '#e6faf4',
          200: '#ccf5e8',
          300: '#1e2030',  // card bg
          400: '#181a2b',  // card hover
          500: '#0d1117',  // main bg
          600: '#0a0d12',
          700: '#080b0f',
        }
      },
      backgroundImage: {
        'grid-pattern': 'linear-gradient(to right, rgba(0,212,170,0.03) 1px, transparent 1px), linear-gradient(to bottom, rgba(0,212,170,0.03) 1px, transparent 1px)',
      },
      boxShadow: {
        'veil': '0 0 20px rgba(0, 212, 170, 0.2)',
        'veil-lg': '0 0 40px rgba(0, 212, 170, 0.3)',
      },
      animation: {
        'float': 'float 6s ease-in-out infinite',
        'pulse-glow': 'pulse-glow 2s ease-in-out infinite',
        'shimmer': 'shimmer 2s infinite',
      },
      keyframes: {
        float: {
          '0%, 100%': { transform: 'translateY(0px)' },
          '50%': { transform: 'translateY(-10px)' },
        },
        'pulse-glow': {
          '0%, 100%': { opacity: '1', transform: 'scale(1)' },
          '50%': { opacity: '0.6', transform: 'scale(0.85)' },
        },
        shimmer: {
          '0%': { backgroundPosition: '-200% 0' },
          '100%': { backgroundPosition: '200% 0' },
        },
      },
    },
  },
  plugins: [],
}
