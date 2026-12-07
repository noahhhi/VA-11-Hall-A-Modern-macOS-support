#ifndef BS_OGG_VORBIS_STREAM_H
#define BS_OGG_VORBIS_STREAM_H

#include <stdint.h>
#include <stdlib.h>
#include <string.h>

// Ogg pages carry independent sequence numbers and checksums per logical
// stream. Copying only pages for the selected serial preserves both.
static size_t oggPageSize(const uint8_t* page, size_t remaining, size_t* headerSize) {
    if (remaining < 27 || memcmp(page, "OggS", 4) != 0 || page[4] != 0) return 0;
    size_t header = 27 + page[26];
    if (header > remaining) return 0;

    size_t payloadSize = 0;
    for (size_t i = 27; i < header; ++i) payloadSize += page[i];
    if (payloadSize > remaining - header) return 0;
    *headerSize = header;
    return header + payloadSize;
}

// Returns owned bytes only for a valid multiplexed Ogg container containing
// Vorbis. In particular, some GMS1.4 assets start with a Theora BOS page,
// which miniaudio's embedded Vorbis decoder does not demultiplex.
static uint8_t* copyOggVorbisStream(const uint8_t* data, size_t size, size_t* copiedSize) {
    *copiedSize = 0;
    if (data == NULL || size < 27 || memcmp(data, "OggS", 4) != 0) return NULL;

    const uint8_t vorbisIdentification[] = {1, 'v', 'o', 'r', 'b', 'i', 's'};
    const uint8_t* serial = NULL;
    size_t selectedSize = 0;
    for (size_t offset = 0; offset < size;) {
        const uint8_t* page = data + offset;
        size_t header;
        size_t length = oggPageSize(page, size - offset, &header);
        if (length == 0) return NULL;
        if (serial == NULL && (page[5] & 3) == 2 &&
            length - header >= sizeof(vorbisIdentification) &&
            page[27] >= sizeof(vorbisIdentification) &&
            memcmp(page + header, vorbisIdentification, sizeof(vorbisIdentification)) == 0) {
            serial = page + 14;
        }
        if (serial != NULL && memcmp(page + 14, serial, 4) == 0) selectedSize += length;
        offset += length;
    }
    if (serial == NULL || selectedSize == size) return NULL;

    uint8_t* selected = malloc(selectedSize);
    if (selected == NULL) return NULL;
    size_t written = 0;
    for (size_t offset = 0; offset < size;) {
        const uint8_t* page = data + offset;
        size_t header;
        size_t length = oggPageSize(page, size - offset, &header);
        if (length == 0) {
            free(selected);
            return NULL;
        }
        if (memcmp(page + 14, serial, 4) == 0) {
            if (length > selectedSize - written) {
                free(selected);
                return NULL;
            }
            memcpy(selected + written, page, length);
            written += length;
        }
        offset += length;
    }
    *copiedSize = written;
    return selected;
}

#endif
