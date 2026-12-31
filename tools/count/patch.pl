# ABOUTME: Reads Rhei.xs and prints it with the count built in: each moment is charged to one activity, and each call is looked at.
# ABOUTME: It finds its places by their text. If Rhei.xs has changed there, it dies and names the place.
my $dir = $0 =~ s{[^/]*\z}{}r;
undef $/;
$_ = <>;
my $clock = <<'C';
#include <time.h>
enum { C_OTHER, C_FIRST, C_SETTLE, C_FOLLOW, C_SHARED, C_ARGS, C_STATE, C_JOIN, C_LOOSE, C_N };
static const char *const cnt_name[] = { "other", "first", "settle", "follow_again", "shared_again", "args", "state", "join", "anytime" };
static struct { double t, w, b; } cnt[C_N];
static struct { int c; double t, w; } cnt_at[100000];
static int cnt_n; static double cnt_t, cnt_w, cnt_t0; static const UV *cnt_work;
static double cnt_clock(void) { struct timespec t; clock_gettime(CLOCK_MONOTONIC, &t); return t.tv_sec + t.tv_nsec * 1e-9; }
static void cnt_tick(void) { const double t = cnt_clock(), w = cnt_work ? (double)*cnt_work : 0; const int c = cnt_at[cnt_n].c;
  cnt[c].t += t - cnt_t; cnt[c].w += w - cnt_w; cnt_at[cnt_n].t += t - cnt_t; cnt_at[cnt_n].w += w - cnt_w; cnt_t = t; cnt_w = w; }
static void cnt_push(int c) { cnt_tick(); cnt_n++; cnt_at[cnt_n].c = c; cnt_at[cnt_n].t = cnt_at[cnt_n].w = 0; }
static void cnt_pop(void) { cnt_tick(); cnt_n--; }
C
s/(\n[^\n]*\ntake\(pTHX_ chunk)/"\n$clock$1"/se or die "take";
s/(    b->used \+= size;\n    return \(char \*\)b)/    cnt[cnt_at[cnt_n].c].b += size;\n$1/ or die "bytes";
# wrappers
sub wrap { my ($name, $params, $pass, $before, $after, $type) = @_; $type //= 'items';
  s/\n\Q$name\E\(pTHX_ \Q$params\E\)\n(\{.*?\n\}\n)/"\n${name}_x(pTHX_ $params)\n$1\nstatic $type\n$name(pTHX_ $params)\n{\n$before" . ($type eq 'void' ? "    ${name}_x(aTHX_ $pass);\n$after" : "    const $type it = ${name}_x(aTHX_ $pass);\n${after}    return it;\n") . "}\n"/se or die $name }
my $subs = <<'C';
#define CNT_SUBS 40000
static struct { U32 first, settle, follow, shared, calls; double t, w, max_t, max_w, first_t; } cnt_sub[CNT_SUBS];
static void cnt_before(pTHX_ rhei *r, state *s, atom code, const items *args, const op_t *o, sub_t *sub);
static void cnt_after(pTHX_ rhei *r, state *s, const op_t *o, sub_t *sub);
C
wrap('read_once', 'rhei *r, sub_t *sub, run *now, frame *up', 'r, sub, now, up', <<'C', <<'C', 'bool');
    const int i = sub->index, kind = !cnt_sub[i].first ? C_FIRST : now->is_read ? C_SHARED : now->nuses == 12345 ? C_SETTLE : C_FOLLOW;
    (kind == C_FIRST ? cnt_sub[i].first++ : kind == C_SETTLE ? cnt_sub[i].settle++ : kind == C_SHARED ? cnt_sub[i].shared++ : cnt_sub[i].follow++);
    cnt_push(kind);
C
    cnt_tick();
    { const double t = cnt_at[cnt_n].t, w = cnt_at[cnt_n].w; cnt_sub[i].t += t; cnt_sub[i].w += w;
      if (kind == C_FIRST) cnt_sub[i].first_t = t;
      if (t > cnt_sub[i].max_t) cnt_sub[i].max_t = t; if (w > cnt_sub[i].max_w) cnt_sub[i].max_w = w; }
    if (!now->is_read) now->nuses = 12345;
    cnt_pop();
C
s/(\nstatic bool\nread_once_x)/"\n$subs$1"/se or die "subs";
wrap('read_shared', 'rhei *r, sub_t *sub, run *of', 'r, sub, of', "    cnt_push(C_JOIN);\n", "    cnt_pop();\n", 'void');
wrap('call_shared', 'rhei *r, state *s, sub_t *sub, int want', 'r, s, sub, want', "    cnt_push(C_STATE);\n", "    cnt_pop();\n");
s/: of      \? call_again\(aTHX_ r, s, sub, of\)/: of      ? cnt_call_again(aTHX_ r, s, sub, of)/ or die "again";
s/\ncall_sub\(pTHX_ rhei \*r, state \*s, atom code, const items \*args, const op_t \*o,\n         int want\)\n(\{.*?\n\}\n)/"\ncall_sub_x(pTHX_ rhei *r, state *s, atom code, const items *args, const op_t *o,\n         int want)\n$1" . <<'C'/se or die "call_sub";

static items
call_sub(pTHX_ rhei *r, state *s, atom code, const items *args, const op_t *o, int want)
{
    sub_t *sub = r->sub_at[r->atoms[code].b];
    items it;
    if (sub->is_c || sub->cannot)
        return call_sub_x(aTHX_ r, s, code, args, o, want);
    cnt_sub[sub->index].calls++;
    cnt_push(C_ARGS);
    cnt_before(aTHX_ r, s, code, args, o, sub);
    it = call_sub_x(aTHX_ r, s, code, args, o, want);
    cnt_after(aTHX_ r, s, o, sub);
    cnt_pop();
    return it;
}
C
s/(\nstatic items\ncall_sub_x)/"\nstatic items cnt_call_again(pTHX_ rhei *r, state *s, sub_t *sub, run *of) { items it; cnt_push(C_STATE); it = call_again(aTHX_ r, s, sub, of); cnt_pop(); return it; }\n$1"/se or die "ca";
s/(\nstatic state\nany_time\(pTHX_ rhei \*r, const sub_t \*sub\)\n)(\{.*?\n\}\n)/"\nstatic state\nany_time_x(pTHX_ rhei *r, const sub_t *sub)\n$2\nstatic state\nany_time(pTHX_ rhei *r, const sub_t *sub)\n{ state it; cnt_push(C_LOOSE); it = any_time_x(aTHX_ r, sub); cnt_pop(); return it; }\n"/se or die "any";
# time
s/(    if \(r->work > r->had_work \+ MOST_WORK \/ part\))/    { static U32 n; static double most; if (!(++n & 1023)) { if (!most) most = getenv("CNT_T") ? atof(getenv("CNT_T")) : 90; if (cnt_t0 && cnt_clock() - cnt_t0 > most) too_much(aTHX_ r, "COUNT: out of time"); } }\n$1/ or die "time";
my $calls = do { local $/; open my $f, '<', $dir . 'calls.c' or die "calls.c: $!"; <$f> };
s/(\nstatic void\nfollow\(pTHX_ rhei \*r\)\n)(\{.*?\n\}\n)/"\nstatic void\nfollow_x(pTHX_ rhei *r)\n$2\n$calls"/se or die "follow";
print;
