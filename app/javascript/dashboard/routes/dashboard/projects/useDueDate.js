import { useI18n } from 'vue-i18n';
import {
  currentDateLocale,
  dateTimeFormat,
} from 'shared/helpers/localizedDate';
import { daysUntilDue } from './constants';

// Dates are bare `YYYY-MM-DD`, read as local midnight (see daysUntilDue).
export function useDueDate() {
  const { t } = useI18n();

  const formatDate = date =>
    date
      ? dateTimeFormat(currentDateLocale(), {
          day: 'numeric',
          month: 'short',
        }).format(new Date(`${date}T00:00:00`))
      : '';

  const relativeDue = date => {
    const days = daysUntilDue(date);
    if (days < 0) return t('PROJECTS.DUE.LATE', -days, { count: -days });
    if (days === 0) return t('PROJECTS.DUE.TODAY');
    if (days === 1) return t('PROJECTS.DUE.TOMORROW');
    return t('PROJECTS.DUE.IN_DAYS', days, { count: days });
  };

  return { formatDate, relativeDue };
}
