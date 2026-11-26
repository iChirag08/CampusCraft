import prisma from '@/lib/prisma';

const WP_FEEDS = [
  {
    category: 'Placements',
    wpUrl: 'https://happenings.lpu.in/wp-json/wp/v2/posts?categories=620&per_page=6&_fields=title,link,excerpt,date',
    rssUrl: 'https://happenings.lpu.in/category/placements/feed/',
  },
  {
    category: 'Events',
    wpUrl: 'https://happenings.lpu.in/wp-json/wp/v2/posts?categories=599&per_page=6&_fields=title,link,excerpt,date',
    rssUrl: 'https://happenings.lpu.in/category/events-and-visitors/feed/',
  },
  {
    category: 'Announcements',
    wpUrl: 'https://happenings.lpu.in/wp-json/wp/v2/posts?categories=607&per_page=4&_fields=title,link,excerpt,date',
    rssUrl: 'https://happenings.lpu.in/category/announcements/feed/',
  },
];

function decodeText(value = '') {
  return value
    .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1')
    .replace(/<[^>]*>/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&quot;/g, '"')
    .replace(/&#0*39;|&apos;|&rsquo;|&lsquo;/g, "'")
    .replace(/&ldquo;|&rdquo;/g, '"')
    .replace(/&ndash;|&mdash;/g, '-')
    .replace(/&nbsp;/g, ' ')
    .replace(/&lt;/g, '<')
    .replace(/&gt;/g, '>')
    .replace(/&#x([\da-f]+);/gi, (_, code) => String.fromCodePoint(parseInt(code, 16)))
    .replace(/&#(\d+);/g, (_, code) => String.fromCodePoint(Number(code)))
    .replace(/\s+/g, ' ')
    .trim();
}

function readXmlTag(item, tag) {
  const match = item.match(new RegExp(`<${tag}(?:\\s[^>]*)?>([\\s\\S]*?)<\\/${tag}\\s*>`, 'i'));
  return match ? decodeText(match[1]) : '';
}

async function fetchCategoryFeed(feed) {
  try {
    const wpRes = await fetch(feed.wpUrl, {
      headers: { 'User-Agent': 'CampusCraft-LPU/1.0' },
      next: { revalidate: 900 },
      signal: AbortSignal.timeout(10000),
    });
    if (wpRes.ok) {
      const posts = await wpRes.json();
      if (Array.isArray(posts) && posts.length > 0) {
        return posts
          .map((post) => ({
            title: decodeText(post?.title?.rendered || ''),
            link: String(post?.link || ''),
            description: decodeText(post?.excerpt?.rendered || ''),
            date: post?.date ? new Date(post.date).toISOString() : new Date().toISOString(),
            category: feed.category,
          }))
          .filter((item) => item.title && /^https:\/\/happenings\.lpu\.in\//i.test(item.link));
      }
    }
  } catch {
    // Fall back to category RSS below
  }

  try {
    const rssRes = await fetch(feed.rssUrl, {
      headers: { 'User-Agent': 'CampusCraft-LPU/1.0' },
      next: { revalidate: 900 },
      signal: AbortSignal.timeout(10000),
    });
    if (!rssRes.ok) return [];
    const xml = await rssRes.text();
    const items = xml.match(/<item(?:\s[^>]*)?>[\s\S]*?<\/item>/gi) || [];
    return items
      .map((item) => ({
        title: readXmlTag(item, 'title'),
        link: readXmlTag(item, 'link'),
        description: readXmlTag(item, 'description'),
        date: readXmlTag(item, 'pubDate') ? new Date(readXmlTag(item, 'pubDate')).toISOString() : new Date().toISOString(),
        category: feed.category,
      }))
      .filter((item) => item.title && /^https:\/\/happenings\.lpu\.in\//i.test(item.link));
  } catch {
    return [];
  }
}

export async function GET(request) {
  const { searchParams } = new URL(request.url);
  const categoryFilter = (searchParams.get('category') || 'all').toLowerCase();

  try {
    const results = await Promise.all(WP_FEEDS.map(fetchCategoryFeed));
    const combined = results.flat();

    // Deduplicate by URL, keeping Placement classification if an article appears in multiple categories
    const byLink = new Map();
    for (const item of combined) {
      const existing = byLink.get(item.link);
      if (!existing || item.category === 'Placements') {
        byLink.set(item.link, item);
      }
    }
    const freshEvents = Array.from(byLink.values());

    if (freshEvents.length > 0) {
      await Promise.allSettled(
        freshEvents.map((ev) =>
          prisma.newsItem.upsert({
            where: { link: ev.link },
            update: {
              title: ev.title,
              description: ev.description || null,
              category: ev.category,
              source: 'LPU Happenings',
              postedAt: new Date(ev.date),
            },
            create: {
              title: ev.title,
              description: ev.description || null,
              category: ev.category,
              source: 'LPU Happenings',
              link: ev.link,
              postedAt: new Date(ev.date),
            },
          })
        )
      );
    }

    const where =
      categoryFilter === 'placements'
        ? { category: 'Placements' }
        : categoryFilter === 'events'
        ? { category: 'Events' }
        : categoryFilter === 'announcements'
        ? { category: 'Announcements' }
        : {};

    const saved = await prisma.newsItem.findMany({
      where,
      orderBy: { postedAt: 'desc' },
      take: 9,
    });

    const formatted = (saved.length > 0
      ? saved.map((row) => ({
          title: row.title,
          link: row.link,
          description: row.description || '',
          date: row.postedAt.toISOString(),
          category: row.category || 'Events',
        }))
      : freshEvents
          .filter((item) => categoryFilter === 'all' || item.category.toLowerCase() === categoryFilter)
          .sort((a, b) => new Date(b.date).getTime() - new Date(a.date).getTime())
          .slice(0, 9));

    return Response.json(
      {
        events: formatted,
        source: freshEvents.length > 0 ? 'LPU Happenings (Live)' : 'LPU Happenings Archive',
      },
      {
        headers: { 'Cache-Control': 'public, s-maxage=900, stale-while-revalidate=3600' },
      }
    );
  } catch (error) {
    console.error('Failed to fetch LPU Happenings feeds:', error);
    return Response.json({ error: 'Unable to reach LPU Happenings right now.' }, { status: 502 });
  }
}
