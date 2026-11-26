
/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,

  // Keep visited dev routes compiled in memory longer to prevent repeated recompilation
  onDemandEntries: {
    maxInactiveAge: 5 * 60 * 1000,
    pagesBufferLength: 12,
  },

  serverExternalPackages: ['@prisma/client', 'prisma'],

  experimental: {
    proxyClientMaxBodySize: '30mb',
    optimizePackageImports: ['lucide-react', 'framer-motion', 'recharts', 'date-fns', '@clerk/nextjs'],
  },

  webpack: (config, { dev }) => {
    if (dev) {
      config.watchOptions = {
        ...config.watchOptions,
        ignored: ['**/node_modules/**', '**/.git/**', '**/.next/**', '**/tests/**'],
      };
    }
    return config;
  },

  allowedDevOrigins: ['10.37.1.87'],

  images: {
    remotePatterns: [
      { protocol: 'https', hostname: 'images.unsplash.com' },
      { protocol: 'https', hostname: 'api.dicebear.com' },
      { protocol: 'https', hostname: 'eweppvbjxjywyvucjasw.supabase.co' },
    ],
  },
};

export default nextConfig;
