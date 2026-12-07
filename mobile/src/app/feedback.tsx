import { uuid } from 'expo';
import { Redirect, useRouter } from 'expo-router';
import { useRef, useState } from 'react';
import { Keyboard, KeyboardAvoidingView, Platform, Pressable, ScrollView, StyleSheet, Text, TextInput, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { FEEDBACK_MESSAGE_LIMIT, type FeedbackCategory } from '../../../shared/feedback';
import { colors, fonts } from '@/constants/theme';
import { useAuth } from '@/context/AuthContext';
import { usePalette, useTheme } from '@/context/ThemeContext';
import { api, ApiError } from '@/lib/api';

const CATEGORIES: { value: FeedbackCategory; label: string }[] = [
  { value: 'bug', label: 'Report a bug' },
  { value: 'suggestion', label: 'Suggest an improvement' },
];

type Notice = { state: 'error' | 'sent'; text: string };

export default function FeedbackScreen() {
  const router = useRouter();
  const { ready, runner, localDemo } = useAuth();
  const ui = usePalette();
  const { scheme } = useTheme();
  const [category, setCategory] = useState<FeedbackCategory | null>(null);
  const [message, setMessage] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [notice, setNotice] = useState<Notice | null>(null);
  const submissionId = useRef<string | null>(null);
  const requestInProgress = useRef(false);

  if (!ready) return null;
  if (!runner) return <Redirect href="/" />;

  const secondaryText = scheme === 'dark' ? ui.muted : colors.navyMuted;
  const errorText = scheme === 'dark' ? '#FFB9BD' : colors.burgundy;

  async function submitFeedback() {
    if (requestInProgress.current || localDemo) return;
    const details = message.trim();
    if (!category || !details || details.length > FEEDBACK_MESSAGE_LIMIT || details.includes('\0')) {
      const text = !category
        ? 'Choose a feedback category.'
        : `Enter a message of 1 to ${FEEDBACK_MESSAGE_LIMIT} characters.`;
      setNotice({ state: 'error', text });
      return;
    }

    requestInProgress.current = true;
    setSubmitting(true);
    setNotice(null);
    try {
      submissionId.current ??= uuid.v4();
      await api.submitFeedback(category, details, submissionId.current);
      Keyboard.dismiss();
      setMessage('');
      setCategory(null);
      submissionId.current = null;
      setNotice({ state: 'sent', text: 'Thanks. Your feedback was sent.' });
    } catch (error) {
      if (error instanceof ApiError && error.status === 409) submissionId.current = null;
      const text = error instanceof ApiError && error.status === 401
        ? 'Sign in again to send your feedback.'
        : 'Your feedback could not be sent. Please try again.';
      setNotice({ state: 'error', text });
    } finally {
      setSubmitting(false);
      requestInProgress.current = false;
    }
  }

  return (
    <SafeAreaView style={[styles.safe, { backgroundColor: ui.bg }]}>
      <KeyboardAvoidingView style={styles.keyboard} behavior={Platform.OS === 'ios' ? 'padding' : undefined}>
        <ScrollView style={styles.scroll} contentContainerStyle={styles.content} keyboardShouldPersistTaps="handled">
          <View style={styles.form}>
            <Pressable
              accessibilityRole="button"
              onPress={() => router.canGoBack() ? router.back() : router.replace('/settings')}
              style={styles.back}
            >
              <Text style={[styles.buttonText, { color: ui.text }]}>Back to settings</Text>
            </Pressable>

            <Text accessibilityRole="header" style={[styles.title, { color: ui.text }]}>Feedback</Text>
            <View style={styles.fields}>
              <Text style={[styles.label, { color: ui.text }]}>Category</Text>
              <View style={styles.categories}>
                {CATEGORIES.map(({ value, label }) => {
                  const selected = value === category;
                  return (
                    <Pressable
                      key={value}
                      accessibilityRole="button"
                      accessibilityState={{ selected, disabled: submitting }}
                      disabled={submitting}
                      onPress={() => {
                        if (selected) return;
                        submissionId.current = null;
                        setCategory(value);
                        setNotice(null);
                      }}
                      style={[styles.category, { backgroundColor: selected ? ui.text : ui.surface, borderColor: ui.line }]}
                    >
                      <Text style={[styles.buttonText, { color: selected ? ui.bg : ui.text }]}>{label}</Text>
                    </Pressable>
                  );
                })}
              </View>

              <Text style={[styles.label, { color: ui.text }]}>Message</Text>
              <TextInput
                accessibilityLabel="Message"
                editable={!submitting}
                maxLength={FEEDBACK_MESSAGE_LIMIT}
                multiline
                onChangeText={(next) => {
                  submissionId.current = null;
                  setMessage(next);
                  setNotice(null);
                }}
                placeholder="What happened or what would you improve?"
                placeholderTextColor={secondaryText}
                style={[styles.message, { backgroundColor: ui.surface, borderColor: ui.line, color: ui.text }]}
                value={message}
              />
              <Text style={[styles.count, { color: secondaryText }]}>{message.length} / {FEEDBACK_MESSAGE_LIMIT}</Text>
            </View>

            {notice ? (
              <Text
                accessibilityLiveRegion="polite"
                accessibilityRole={notice.state === 'error' ? 'alert' : undefined}
                style={[styles.notice, { color: notice.state === 'error' ? errorText : ui.text }]}
              >
                {notice.text}
              </Text>
            ) : null}
            {localDemo ? (
              <Text style={[styles.notice, { color: secondaryText }]}>Sign in with a runner account to send feedback.</Text>
            ) : null}
            <Pressable
              accessibilityRole="button"
              accessibilityState={{ busy: submitting, disabled: submitting || localDemo }}
              disabled={submitting || localDemo}
              onPress={() => void submitFeedback()}
              style={[styles.submit, (submitting || localDemo) && styles.disabled]}
            >
              <Text style={[styles.buttonText, styles.submitText]}>{submitting ? 'Sending…' : 'Send feedback'}</Text>
            </Pressable>
          </View>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1 },
  keyboard: { flex: 1 },
  scroll: { flex: 1 },
  content: { paddingHorizontal: 22, paddingTop: 8, paddingBottom: 24, alignItems: 'center' },
  form: { width: '100%', maxWidth: 560 },
  back: { minHeight: 44, justifyContent: 'center', alignSelf: 'flex-start' },
  buttonText: { ...fonts.bodySemi, fontSize: 15 },
  title: { ...fonts.display, fontSize: 36, marginTop: 4 },
  fields: { marginTop: 20, gap: 10 },
  label: { ...fonts.bodySemi, fontSize: 16 },
  categories: { flexDirection: 'row', flexWrap: 'wrap', gap: 8, marginBottom: 8 },
  category: {
    flexBasis: 174,
    flexGrow: 1,
    minHeight: 44,
    justifyContent: 'center',
    borderRadius: 12,
    borderWidth: 1,
    paddingHorizontal: 12,
    paddingVertical: 8,
  },
  message: {
    ...fonts.body,
    minHeight: 112,
    borderRadius: 12,
    borderWidth: 1,
    paddingHorizontal: 12,
    paddingVertical: 12,
    fontSize: 16,
    textAlignVertical: 'top',
  },
  count: { ...fonts.body, fontSize: 13, alignSelf: 'flex-end' },
  notice: { ...fonts.bodyMedium, fontSize: 15, marginTop: 12 },
  submit: {
    minHeight: 48,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: colors.burgundy,
    borderRadius: 14,
    marginTop: 16,
    paddingHorizontal: 12,
  },
  disabled: { opacity: 0.55 },
  submitText: { color: colors.white },
});
