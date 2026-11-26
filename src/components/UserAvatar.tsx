'use client';

import React from 'react';
import { getInitials } from '@/lib/utils';

interface UserAvatarProps {
  src?: string | null;
  name?: string | null;
  className?: string;
}

export default function UserAvatar({
  src,
  name,
  className = 'w-10 h-10 rounded-full text-xs',
}: UserAvatarProps) {
  const displayName = name || 'CampusCraft User';
  if (src) {
    return (
      <img
        src={src}
        alt={displayName}
        className={`${className} object-cover`}
      />
    );
  }

  return (
    <div
      aria-label={displayName}
      className={`${className} bg-primary-100 text-primary font-bold flex items-center justify-center select-none shrink-0`}
    >
      {getInitials(displayName)}
    </div>
  );
}
