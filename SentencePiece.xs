#include <sentencepiece_processor.h>
#include <string>
#include <vector>

#define PERL_NO_GET_CONTEXT
#include "EXTERN.h"
#include "perl.h"
#include "XSUB.h"

using sentencepiece::SentencePieceProcessor;

static SentencePieceProcessor *sv_to_proc(pTHX_ SV *self) {
    if (!SvROK(self) || !sv_derived_from(self, "PDL::ML::Token::SentencePiece")) {
        croak("Expected a PDL::ML::Token::SentencePiece object");
    }
    SentencePieceProcessor *proc = INT2PTR(SentencePieceProcessor *, SvIV(SvRV(self)));
    if (proc == NULL) {
        croak("PDL::ML::Token::SentencePiece object has already been destroyed");
    }
    return proc;
}

MODULE = PDL::ML::Token::SentencePiece    PACKAGE = PDL::ML::Token::SentencePiece

PROTOTYPES: DISABLE

SV *
_new(klass)
    const char *klass
  CODE:
    SentencePieceProcessor *proc = new SentencePieceProcessor();
    RETVAL = sv_setref_pv(newSV(0), klass, (void *)proc);
  OUTPUT:
    RETVAL

void
DESTROY(self)
    SV *self
  CODE:
    if (SvROK(self) && sv_derived_from(self, "PDL::ML::Token::SentencePiece")) {
        SentencePieceProcessor *proc = INT2PTR(SentencePieceProcessor *, SvIV(SvRV(self)));
        if (proc != NULL) {
            delete proc;
            sv_setiv(SvRV(self), 0);
        }
    }

int
_load(self, filename)
    SV *self
    const char *filename
  CODE:
    SentencePieceProcessor *proc = sv_to_proc(aTHX_ self);
    auto status = proc->Load(filename);
    RETVAL = status.ok() ? 1 : 0;
  OUTPUT:
    RETVAL

int
piece_size(self)
    SV *self
  CODE:
    SentencePieceProcessor *proc = sv_to_proc(aTHX_ self);
    RETVAL = proc->GetPieceSize();
  OUTPUT:
    RETVAL

SV *
_encode_as_ids(self, text)
    SV *self
    const char *text
  CODE:
    SentencePieceProcessor *proc = sv_to_proc(aTHX_ self);
    AV *av = newAV();
    char errbuf[512];
    int failed = 0;
    {
        try {
            std::vector<int> ids;
            auto status = proc->Encode(text, &ids);
            if (!status.ok()) {
                snprintf(errbuf, sizeof(errbuf), "SentencePiece::Encode failed: %s", status.ToString().c_str());
                failed = 1;
            } else {
                av_extend(av, ids.size());
                for (int id : ids) {
                    av_push(av, newSViv(id));
                }
            }
        } catch (const std::exception &e) {
            snprintf(errbuf, sizeof(errbuf), "SentencePiece::Encode exception: %s", e.what());
            failed = 1;
        } catch (...) {
            snprintf(errbuf, sizeof(errbuf), "SentencePiece::Encode unknown C++ exception");
            failed = 1;
        }
    }
    if (failed) {
        SvREFCNT_dec((SV *)av);
        croak("%s", errbuf);
    }
    RETVAL = newRV_noinc((SV *)av);
  OUTPUT:
    RETVAL

SV *
_decode_ids(self, ids_av)
    SV *self
    AV *ids_av
  CODE:
    SentencePieceProcessor *proc = sv_to_proc(aTHX_ self);
    SV *res_sv = NULL;
    char errbuf[512];
    int failed = 0;
    {
        try {
            std::vector<int> ids;
            SSize_t len = av_len(ids_av) + 1;
            ids.reserve(len > 0 ? len : 0);
            for (SSize_t i = 0; i < len; i++) {
                SV **elem = av_fetch(ids_av, i, 0);
                ids.push_back(elem ? (int)SvIV(*elem) : 0);
            }
            std::string out;
            auto status = proc->Decode(ids, &out);
            if (!status.ok()) {
                snprintf(errbuf, sizeof(errbuf), "SentencePiece::Decode failed: %s", status.ToString().c_str());
                failed = 1;
            } else {
                res_sv = newSVpvn(out.data(), out.size());
                SvUTF8_on(res_sv);
            }
        } catch (const std::exception &e) {
            snprintf(errbuf, sizeof(errbuf), "SentencePiece::Decode exception: %s", e.what());
            failed = 1;
        } catch (...) {
            snprintf(errbuf, sizeof(errbuf), "SentencePiece::Decode unknown C++ exception");
            failed = 1;
        }
    }
    if (failed) {
        croak("%s", errbuf);
    }
    RETVAL = res_sv;
  OUTPUT:
    RETVAL
