import * as Icons from 'lucide-react';
import { FC } from 'react';

type Props = {
  name: keyof typeof Icons;
  className?: string;
};

export const Lucide: FC<Props> = ({ name, className }) => {
  const Icon = Icons[name];
  // eslint-disable-next-line @typescript-eslint/ban-ts-comment
  // @ts-ignore -- dynamic component
  return <Icon className={className} />;
};
