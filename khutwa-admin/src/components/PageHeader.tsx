import type { ReactNode } from 'react';
import { useLang } from '../i18n/LangContext';

interface PageHeaderProps {
  title: string;
  subtitle: string;
  /** Pages that report on a period pass these; others get no selector. */
  range?: 'week' | 'month' | 'quarter';
  onRangeChange?: (r: 'week' | 'month' | 'quarter') => void;
  extra?: ReactNode;
}

export function PageHeader({ title, subtitle, range, onRangeChange }: PageHeaderProps) {
  const { t } = useLang();
  const ranges: { key: 'week' | 'month' | 'quarter'; labelKey: 'rangeWeek' | 'rangeMonth' | 'rangeQuarter' }[] = [
    { key: 'week', labelKey: 'rangeWeek' },
    { key: 'month', labelKey: 'rangeMonth' },
    { key: 'quarter', labelKey: 'rangeQuarter' },
  ];

  return (
    <div className="flex shrink-0 items-center gap-4 border-b border-[#E8E0D5] bg-[#F6F2EC] px-[30px] py-5">
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <div className="text-2xl font-semibold tracking-[-.4px]">{title}</div>
        <div className="text-[13.5px] font-light text-[#6B807C]">{subtitle}</div>
      </div>
      {range && onRangeChange ? (
      <div className="flex shrink-0 gap-[3px] rounded-[13px] border border-[#E8E0D5] bg-white p-1">
        {ranges.map((r) => (
          <button
            key={r.key}
            onClick={() => onRangeChange(r.key)}
            className={`rounded-[10px] px-[15px] py-2 text-[12.5px] ${
              range === r.key ? 'bg-[#14312C] font-semibold text-[#F6F2EC]' : 'font-normal text-[#6B807C]'
            }`}
          >
            {t(r.labelKey)}
          </button>
        ))}
      </div>
      ) : null}
    </div>
  );
}
