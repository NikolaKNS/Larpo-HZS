import { StyleSheet, Text, View } from 'react-native';

import { avatarFontFamily, DEFAULT_AVATAR, type AvatarStyle } from '@/constants/avatar';

type Props = {
  bib: string;
  avatar?: AvatarStyle | null;
  size?: number;
};

export function BibAvatar({ bib, avatar, size = 56 }: Props) {
  const style = avatar ?? DEFAULT_AVATAR;
  const fontSize = Math.max(18, size * (bib.length > 3 ? 0.32 : 0.42));

  return (
    <View
      style={[
        styles.mark,
        {
          width: size,
          height: size,
          borderRadius: size / 2,
          backgroundColor: style.background,
          borderWidth: style.background === '#FFFFFF' ? 1 : 0,
          borderColor: '#D5DAE6',
        },
      ]}
      accessibilityLabel={`Bib ${bib}`}
    >
      <Text
        style={{
          fontFamily: avatarFontFamily(style.fontId),
          fontWeight: '700',
          fontSize,
          color: style.textColor,
          letterSpacing: 0.4,
        }}
      >
        {bib}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  mark: {
    alignItems: 'center',
    justifyContent: 'center',
    overflow: 'hidden',
  },
});
