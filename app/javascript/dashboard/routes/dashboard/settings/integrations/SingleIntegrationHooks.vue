<script setup>
import { computed, ref } from 'vue';
import { useI18n } from 'vue-i18n';
import { useStore } from 'dashboard/composables/store';
import { useAlert } from 'dashboard/composables';
import { useIntegrationHook } from 'dashboard/composables/useIntegrationHook';
import { useBranding } from 'shared/composables/useBranding';
import Button from 'dashboard/components-next/button/Button.vue';
import Select from 'dashboard/components-next/select/Select.vue';

const props = defineProps({
  integrationId: {
    type: String,
    required: true,
  },
});

defineEmits(['add', 'delete']);

const { integration, hasConnectedHooks } = useIntegrationHook(
  props.integrationId
);

const { replaceInstallationName } = useBranding();
const { t } = useI18n();
const store = useStore();

const connectedHook = computed(() => integration.value.hooks[0]);
// Select settings shown on the hook can be changed without reconnecting, e.g. the Claude model.
const editableFields = computed(() =>
  (integration.value.settings_form_schema || []).filter(
    field =>
      field.type === 'select' &&
      (integration.value.visible_properties || []).includes(field.name)
  )
);
const isUpdating = ref(false);

const fieldValue = field =>
  connectedHook.value.settings?.[field.name] ?? field.default;

const updateSetting = async (field, value) => {
  isUpdating.value = true;
  try {
    await store.dispatch('integrations/updateHook', {
      hookId: connectedHook.value.id,
      settings: { [field.name]: value },
    });
    useAlert(t('INTEGRATION_APPS.UPDATE.API.SUCCESS_MESSAGE'));
  } catch (error) {
    useAlert(
      error?.response?.data?.message ||
        t('INTEGRATION_APPS.UPDATE.API.ERROR_MESSAGE')
    );
  } finally {
    isUpdating.value = false;
  }
};
</script>

<template>
  <div
    class="outline outline-n-container outline-1 bg-n-card rounded-xl flex-grow overflow-auto p-4"
  >
    <div class="flex items-center justify-center">
      <div class="flex h-16 w-16 items-center justify-center">
        <img
          :src="`/dashboard/images/integrations/${integrationId}.png`"
          class="max-w-full rounded-md border border-n-weak shadow-sm block dark:hidden bg-n-alpha-3 dark:bg-n-alpha-2"
        />
        <img
          :src="`/dashboard/images/integrations/${integrationId}-dark.png`"
          class="max-w-full rounded-md border border-n-weak shadow-sm hidden dark:block bg-n-alpha-3 dark:bg-n-alpha-2"
        />
      </div>
      <div class="flex flex-col justify-center m-0 mx-4 flex-1">
        <h3 class="mb-1 text-heading-1 text-n-slate-12">
          {{ integration.name }}
        </h3>
        <p class="text-n-slate-11 text-body-main">
          {{ replaceInstallationName(integration.description) }}
        </p>
      </div>
      <div class="flex justify-center items-center mb-0 min-w-[15%] shrink-0">
        <div v-if="hasConnectedHooks" class="flex flex-col items-center gap-2">
          <Select
            v-for="field in editableFields"
            :key="field.name"
            :model-value="fieldValue(field)"
            :options="field.options"
            :aria-label="field.label"
            :disabled="isUpdating"
            @update:model-value="value => updateSetting(field, value)"
          />
          <div @click="$emit('delete', integration.hooks[0])">
            <Button
              ruby
              faded
              :label="$t('INTEGRATION_APPS.DISCONNECT.BUTTON_TEXT')"
            />
          </div>
        </div>
        <div v-else>
          <Button
            blue
            faded
            :label="$t('INTEGRATION_APPS.CONNECT.BUTTON_TEXT')"
            @click="$emit('add')"
          />
        </div>
      </div>
    </div>
  </div>
</template>
