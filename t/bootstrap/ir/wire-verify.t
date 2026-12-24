# ABOUTME: B::SoN's verifier (SoN::Verify, found through PERL5_SON_LIB) over the wire v2 of chalk's
# ABOUTME: lib/**/*.pm and of the audit probes: no violation of any rule, but those held by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use JSON::PP ();
use Chalk::Sereal::Decoder;
use Digest::SHA qw(sha256_hex);
use File::Path qw(make_path);
use File::Spec;
use File::Copy ();
use Chalk::Test::Temp;
use POSIX ();

# WHY (wire v2 plan, stage 5; section 8.2). The memory rules the producer is
# held to are checked on the wires of chalk's own code and of the probes in
# chalk's suite too -- by the producer's one implementation of them, not a
# second copy here ("two lists drift").
#
#   EVERY RULE IS HARD (stage 10): a violation of any rule SoN::Verify
#   names -- V1-V11, memory-as-value -- fails, but those %HELD names, each
#   with why. (Until stage 10 V8's other rules and V9 were held to a
#   baseline file, empty since stage 8: deleted.)
#
# A WIRE IS CACHED (it takes B::SoN about an hour over chalk's lib) under
# CHALK_WIRE_CACHE (default: a directory in the temp dir), keyed by the
# producer's content (every .pm under PERL5_SON_LIB) and the file's; a lib
# module's wire also by the content of each chalk module it follows. A wire
# that timed out or wrote no wire is a failure, never a missing row.
#
#   SON_WIRE_JOBS=N              compiles at a time (default 2)
#   SON_WIRE_TIMEOUT=S           per compile (default 900)
my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/SoN/Verify.pm";
unshift @INC, $SON;
require SoN::Verify;
use Chalk::IR::Loader::WireReads;

# A VIOLATION HELD, by file, graph and rule, each with why it is
# not fixed yet. One that no longer occurs is printed: take it out.
my %HELD = (
    # (probes pl13 and aun17f, a list assignment to package scalars that is
    # its sub's value, were held here as `record`: B::SoN gives the Return
    # its two readings now, the targets after it and the right side's count)
    # (DynaLoader's two, held here as "not traced yet", are gone: perl
    # compiles it before B::SoN turns the peephole off, and B::SoN now
    # refuses its aelemfast by name -- the producer's
    # t/wire-a-fused-element-op-is-refused.t)
    # The goal audit's probes (2026-11-22), held here as the producer's ratchet held them:
    # (aun6, `${"main::g"} += 10` as its sub's value, is gone: B::SoN names
    # the store as the read's memory version -- the producer's
    # t/wire-a-compound-store-through-a-reference-is-read-at-its-version.t)
    # (aun5d, a division that may fault after a `next unless` guard in a loop
    # body, is gone: B::SoN pins in the rest of the body -- the producer's
    # t/wire-the-rest-after-a-loop-guard-pins-what-may-fault.t)
    # (rea12, held here at 8f6e3670, is gone: B::SoN reads @a at its store's
    # version, and T2 returns a package array)
);
my $jobs     = $ENV{SON_WIRE_JOBS}    // 2;
my $limit    = $ENV{SON_WIRE_TIMEOUT} // 900;

# the producer's content, every module of it
my $producer = do {
    my @pm;
    my $walk;
    $walk = sub ($d) {
        opendir my $dh, $d or return;
        for my $e ( sort readdir $dh ) {
            next if $e =~ /\A\./;
            my $p = "$d/$e";
            if    ( -d $p )        { $walk->($p) }
            elsif ( $p =~ /\.pm\z/ ) { push @pm, $p }
        }
    };
    $walk->($SON);
    sha256_hex( map { ( $_ =~ s/\A\Q$SON\E//r, slurp($_) ) } @pm );
};
my $CACHE = ( $ENV{CHALK_WIRE_CACHE} // File::Spec->catdir( File::Spec->tmpdir, "chalk-wire-verify-$<" ) ) . "/$producer";
make_path($CACHE);

sub slurp ($f) { open my $fh, '<:raw', $f or return ''; local $/; my $s = readline($fh); return $s // '' }
my %SHA;
sub sha_of ($f) { return $SHA{$f} //= sha256_hex( slurp($f) ) }

# The chalk modules a wire followed (a graph's `module`), as lib/ files.
sub deps_of ($w) {
    my %d;
    for my $g ( values +( $w->{methods} // {} )->%* ) {
        my $m = ref $g eq 'HASH' ? $g->{module} : undef;
        next unless defined $m && $m =~ /\AChalk::/;
        my $f = 'lib/' . ( $m =~ s{::}{/}gr ) . '.pm';
        $d{$f} = 1 if -f $f;
    }
    return sort keys %d;
}

# wire_in($f) -> the wire in $f, as chalk's loader reads one (Sereal); undef for no wire.
sub wire_in ($f) { return eval { Chalk::Sereal::Decoder->new->decode( slurp($f) ) } }

# fresh($file) -> whether the cache holds a wire for this content (keep read it once);
# cached($file) -> that wire, decoded.
my $json = JSON::PP->new->utf8->canonical;
sub fresh ($file) {
    my $base = "$CACHE/" . sha_of($file);
    my $meta = eval { $json->decode( slurp("$base.deps") ) } or return 0;
    return !( grep { sha_of($_) ne $meta->{$_} } keys %$meta ) && -s "$base.sereal" ? 1 : 0;
}
sub cached ($file) { return fresh($file) ? wire_in( "$CACHE/" . sha_of($file) . '.sereal' ) : undef }

# compile($file): B::SoN's wire v2 of $file into the cache (nothing on failure).
# `partial`: the wire of what compiled, as the producer's tools/wire-verify.pl
# asks -- since tk45 B::SoN writes none for a file perl reports errors in, and
# a Node/*.pm (a class reopened) or a probe perl rejects does not compile alone.
sub compile ($file) {
    my $base = "$CACHE/" . sha_of($file);
    my $rc = system( "ulimit -v 4000000; PERL_HASH_SEED=0 /usr/bin/timeout $limit $^X -I$SON -Ilib "
            . "-MO=-q,SoN,sereal,not_package=SoN,partial '$file' > '$base.tmp$$' 2>/dev/null" );
    my $exit = $rc >> 8;
    keep( "$base.tmp$$", !( $exit == 124 || ( $exit > 128 && $exit < 160 ) || ( $rc & 127 ) ) );
}

# keep($tmp, $ok): the wire in $tmp into the cache, with the deps it followed,
# when the compile ended well and wrote one; else nothing.
sub keep ( $tmp, $ok ) {
    my $w = $ok && -s $tmp ? wire_in($tmp) : undef;
    unless ($w) { unlink $tmp; return 0 }
    my $base = $tmp =~ s/\.tmp\d*\z//r;
    open my $o, '>', "$base.deps.tmp$$" or die $!;
    print $o $json->encode( { map { ( $_ => sha_of($_) ) } deps_of($w) } );
    close $o;
    rename $tmp, "$base.sereal";
    return rename "$base.deps.tmp$$", "$base.deps";
}

my @lib    = do { my @f; my $w; $w = sub ($d) { opendir my $dh, $d or return; for ( sort readdir $dh ) { next if /\A\./; my $p = "$d/$_"; -d $p ? $w->($p) : /\.pm\z/ ? push( @f, $p ) : () } }; $w->('lib'); @f };
my @probes = sort glob 't/data/audit-probes/*.pl';
ok( scalar(@lib) > 100 && scalar(@probes) > 100, sprintf( 'the sets: %d lib modules, %d probes', scalar @lib, scalar @probes ) );

# fill the cache, $jobs at a time (@unread: a wire that compiled and does not
# read -- a format this file does not know, compiled a second time unseen):
my @unread;
# through B::SoN's fork server (B::SoN
# loaded once, each wire -MO's) where the producer has SoN::WireBatch,
# else one -MO each
{
    my @todo = grep { !fresh($_) } @lib, @probes;
    if ( @todo && eval { local @INC = ( $SON, @INC ); require SoN::WireBatch } ) {
        my %seen;    # (one compile per content: two files alike are one cache entry)
        my @one = grep { !$seen{ sha_of($_) }++ } @todo;
        # THE PROBES AS THE PROBES GATE COMPILES THEM (AuditProbe::precompile,
        # through the gates' shared wire cache, SON_WIRE_SHARE: compiled once a
        # run). A wire that compiled whole (status 0) is the `partial` one, byte
        # for byte: B::SoN reads `partial` only where perl reported errors; and
        # -Ilib changes no probe's wire (both measured over all 23594 probes,
        # 2026-12-08). The others are compiled below, with `partial`.
        my %probe = map { ( $_ => 1 ) } @probes;
        my $pre = do {
            require Chalk::CodeGen::Harness::AuditProbe;
            my $dir = Chalk::Test::Temp->dir;
            Chalk::CodeGen::Harness::AuditProbe::precompile( [ grep { $probe{$_} } @one ], $dir, $jobs, $limit );
        };
        for my $f ( sort keys %$pre ) {
            next unless ( $pre->{$f}{status} // 1 ) == 0;
            my $tmp = "$CACHE/" . sha_of($f) . ".tmp$$";
            File::Copy::move( $pre->{$f}{out}, $tmp ) or die "$tmp: $!";
            keep( $tmp, 1 ) or push @unread, $f;
        }
        @one = grep { !fresh($_) } @one;
        # (chalk's lib as the producer's ratchet compiles it: the same key)
        local $ENV{PERL_HASH_SEED}    = 0;
        local $ENV{PERL_PERTURB_KEYS} = 0;
        my %tmp   = map { $_ => "$CACHE/" . sha_of($_) . '.tmp' } @one;
        my $share = $ENV{SON_WIRE_SHARE} && SoN::WireBatch->can('share_key') ? $ENV{SON_WIRE_SHARE} : undef;
        SoN::WireBatch->new( opts => 'sereal,not_package=SoN,partial', jobs => $jobs, timeout => $limit,
            inc => ['lib'], share => $share, done => sub ( $out, $st ) { keep( $out, !( $st & 127 ) ) } )
            ->compile( map { [ $_, $tmp{$_} ] } sort keys %tmp );
    }
    else {
        my %kids;
        for my $f (@todo) {
            if ( keys %kids >= $jobs ) { delete $kids{ waitpid -1, 0 } }
            my $pid = fork // die "fork: $!";
            # _exit, not exec of a program that may not be there (macOS has no
            # /bin/true): a child that got past this line would run the loop too.
            if ( !$pid ) { compile($f); POSIX::_exit(0) }
            $kids{$pid} = 1;
        }
        waitpid $_, 0 for keys %kids;
    }
}

# verify each set: every violation is hard, but those %HELD names
my ( @hard, @dropped, %held, @disagree );
for my $f ( @lib, @probes ) {
    my $w = cached($f);
    unless ($w) { push @dropped, $f; next }
    die "$f: B::SoN wrote wire version " . ( $w->{version} // 1 ) . ", not 2\n" unless ( $w->{version} // 1 ) == 2;
    my @v = SoN::Verify::verify($w)->{violations}->@*;
    # (THE LOADER'S PORT AGREES, graph by graph: L12-L14 refuse a graph
    # where V7, V6 or V2b names a violation, and only there -- fifth final
    # audit, section 3)
    my %flagged = map { ( $_->{graph} => 1 ) } grep { $_->{rule} =~ /\A(?:record|read-unversioned|effect-floating)/ } @v;
    for my $g ( sort keys +( $w->{methods} // {} )->%* ) {
        my $refused = eval { Chalk::IR::Loader::WireReads->new->check( $g, $w->{methods}{$g} ); 1 } ? '' : $@;
        push @disagree, "$f: $g: " . ( $refused ? "the loader refuses what the verifier passes: $refused" : 'the verifier names a read or record rule the loader lets through' )
            if !!$refused != !!$flagged{$g};
    }
    for my $v (@v) {
        my $k = "$f:$v->{graph} $v->{rule}";
        if ( $HELD{$k} ) { $held{$k} = 1; next }
        push @hard, "$f: $v->{graph}#$v->{node} $v->{op} $v->{rule}: $v->{detail}";
    }
}

is( scalar(@unread), 0, 'a wire that compiled reads the first time' );
is_deeply( \@dropped, [], 'every file has a wire (none timed out or wrote no wire)' );
is_deeply( \@disagree, [], "the loader's L12-L14 (WireReads) refuse what V7, V6 and V2b name, and nothing else" ) or diag join "\n", @disagree[ 0 .. ( $#disagree < 30 ? $#disagree : 30 ) ];
is_deeply( \@hard, [], 'no violation of any rule (but those %HELD names)' ) or diag join "\n", @hard[ 0 .. ( $#hard < 30 ? $#hard : 30 ) ];
diag "held, and no longer seen (take it out of %HELD): $_" for grep { !$held{$_} } sort keys %HELD;

done_testing;
