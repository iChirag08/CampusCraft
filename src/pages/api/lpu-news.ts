import { PrismaClient } from "@prisma/client";
import type { NextApiRequest, NextApiResponse } from "next";

const prisma = new PrismaClient();

export default async function handler(req: NextApiRequest, res: NextApiResponse) {
  try {
    const news = await prisma.newsItem.findMany({
      orderBy: { postedAt: "desc" },
    });
    res.status(200).json(news);
  } catch (error) {
    console.error("Failed to fetch LPU news", error);
    res.status(500).json({ error: "Failed to fetch news" });
  } finally {
    await prisma.$disconnect();
  }
}
