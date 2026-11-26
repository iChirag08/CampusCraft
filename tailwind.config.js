
/** @type {import('tailwindcss').Config} */
const config = {
  darkMode: 'class',

  content: [
    "./src/app/**/*.{js,ts,jsx,tsx}",
    "./src/components/**/*.{js,ts,jsx,tsx}",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],

  theme: {
    extend: {
      colors: {
        primary: {
          DEFAULT: '#F68121',
          hover: '#E66E12',
          50: '#FFF5EC',
          100: '#FEE8D4',
          200: '#FCCB92',
          300: '#FAB878',
          400: '#F8A255',
          500: '#F68121',
          600: '#DF6D12',
          700: '#B9560C',
          800: '#8F430B',
          900: '#67320D',
        },

        secondary: {
          DEFAULT: '#1779BA',
          hover: '#12679F',
          50: '#EAF5FC',
          100: '#D3EAF8',
          200: '#A9D5F0',
          300: '#75BCE5',
          400: '#419FD5',
          500: '#1779BA',
          600: '#12679F',
          700: '#0F3D64',
        },

        navy: '#0F3D64',
        sidebar: '#FFA95B',
        announcement: '#FCCB92',
        background: '#F8F8F8',
        card: '#FFFFFF',
        foreground: '#3A3A3A',

        muted: {
          DEFAULT: '#56616F',
          foreground: '#56616F',
          light: '#F3F4F6',
        },

        border: '#E5E7EB',
        success: '#15803D',
        warning: '#B45309',
        error: '#B91C1C',
      },

      fontFamily: {
        sans: [
          'Inter',
          '-apple-system',
          'BlinkMacSystemFont',
          'Segoe UI',
          'Roboto',
          'sans-serif',
        ],
      },

      boxShadow: {
        soft: '0 1px 3px rgba(15, 23, 42, 0.05), 0 1px 2px rgba(15, 23, 42, 0.04)',
        'soft-md': '0 4px 12px -3px rgba(15, 23, 42, 0.09), 0 2px 5px -2px rgba(15, 23, 42, 0.05)',
        'soft-lg': '0 12px 28px -8px rgba(15, 23, 42, 0.14), 0 4px 10px -5px rgba(15, 23, 42, 0.07)',
        glow: '0 0 25px -5px rgba(246, 129, 33, 0.24)',
      },

      keyframes: {
        fadeInUp: {
          '0%': { opacity: '0', transform: 'translateY(16px)' },
          '100%': { opacity: '1', transform: 'translateY(0)' },
        },

        floatSlow: {
          '0%, 100%': { transform: 'translateY(0px)' },
          '50%': { transform: 'translateY(-10px)' },
        },

        pulseSlow: {
          '0%, 100%': { opacity: '1' },
          '50%': { opacity: '0.82' },
        },

        shimmer: {
          '0%': { backgroundPosition: '-200% 0' },
          '100%': { backgroundPosition: '200% 0' },
        },
      },

      animation: {
        'fade-in-up': 'fadeInUp 0.7s cubic-bezier(0.16, 1, 0.3, 1) forwards',
        'float-slow': 'floatSlow 5s ease-in-out infinite',
        'float-delayed': 'floatSlow 6s ease-in-out 1.5s infinite',
        'pulse-slow': 'pulseSlow 3s ease-in-out infinite',
        shimmer: 'shimmer 3s linear infinite',
      },
    },
  },

  plugins: [],
};

export default config;
