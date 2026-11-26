import prisma from '@/lib/prisma';

export async function getAllSkills() {
  return await prisma.skill.findMany({
    orderBy: { name: 'asc' },
  });
}

export async function getSkillsByCategory() {
  const skills = await prisma.skill.findMany({
    orderBy: [{ category: 'asc' }, { name: 'asc' }],
  });

  const categories: Record<string, typeof skills> = {};
  for (const s of skills) {
    if (!categories[s.category]) {
      categories[s.category] = [];
    }
    categories[s.category].push(s);
  }
  return categories;
}

export async function ensureSkill(name: string, category: string = 'General') {
  return prisma.skill.upsert({
    where: { name },
    update: {},
    create: { name, category },
  });
}
