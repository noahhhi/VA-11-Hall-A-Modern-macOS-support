// Standalone page-selection test. These fake pages are not decodable audio.
#include "../src/audio/miniaudio/ogg_vorbis_stream.h"
#include <assert.h>

static size_t appendPage(uint8_t* out, uint8_t flags, uint8_t serial,
                         const uint8_t* payload, uint8_t length) {
    memset(out, 0, 28);
    memcpy(out, "OggS", 4);
    out[5] = flags;
    out[14] = serial;
    out[26] = 1;
    out[27] = length;
    memcpy(out + 28, payload, length);
    return 28 + length;
}

int main(void) {
    const uint8_t theora[] = {0x80, 't', 'h', 'e', 'o', 'r', 'a'};
    const uint8_t vorbis[] = {1, 'v', 'o', 'r', 'b', 'i', 's'};
    const uint8_t data[] = {'p', 'a', 'c', 'k', 'e', 't'};
    uint8_t input[256], expected[128];

    size_t offset = appendPage(input, 2, 1, theora, sizeof(theora));
    size_t audioHeader = appendPage(input + offset, 2, 2, vorbis, sizeof(vorbis));
    memcpy(expected, input + offset, audioHeader);
    offset += audioHeader;
    offset += appendPage(input + offset, 0, 1, data, sizeof(data));
    size_t audioEnd = appendPage(input + offset, 4, 2, data, sizeof(data));
    memcpy(expected + audioHeader, input + offset, audioEnd);
    offset += audioEnd;

    size_t outputSize;
    uint8_t* output = copyOggVorbisStream(input, offset, &outputSize);
    assert(output && outputSize == audioHeader + audioEnd);
    assert(memcmp(output, expected, outputSize) == 0);
    free(output);

    assert(!copyOggVorbisStream(input, offset - 1, &outputSize) && outputSize == 0);
    assert(!copyOggVorbisStream(expected, audioHeader + audioEnd, &outputSize) && outputSize == 0);
    assert(!copyOggVorbisStream(input, 28 + sizeof(theora), &outputSize) && outputSize == 0);
    assert(!copyOggVorbisStream(NULL, 0, &outputSize) && outputSize == 0);
    return 0;
}
