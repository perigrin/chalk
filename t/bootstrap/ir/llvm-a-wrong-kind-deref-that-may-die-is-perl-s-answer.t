# ABOUTME: A dereference of a value of the wrong kind dies where it stands (audit 8 R1, R2): the
# ABOUTME: sixteen probes f8-c turned SAME->REFUSED are perl's answer, and their neighbours stay safe.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempfile);
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

sub verdict ($src) {
    my ( $fh, $pl ) = tempfile( SUFFIX => '.pl', UNLINK => 1 );
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

# `$$n = 1` in an eval of a reference of another kind, a string or a number:
# B::SoN's pinned deref is the statement that dies, with its own way out; the
# store through it after cannot die (ttri0111 0287 0288 0643 0995 1171 1523).
# A whole deref of a reference of another kind that nothing reads stands
# where it dies (ttri0512 0646 0691 1571 1683 1693). `\&$n` of a code
# reference is the code; of undef or a number, perl's stub (ttri0678 0854 1206).
for my $id (qw(0111 0287 0288 0643 0995 1171 1523 0512 0646 0691 1571 1683 1693 0678 0854 1206)) {
    my ( $v, $why ) = run_probe("t/data/audit-probes/ttri$id.pl")->@*;
    is( $v, 'SAME', "perl's answer: ttri$id" ) or diag $why;
}
for my $src (
    q{use strict; my $x = 1; my $n = \$x; my $v = eval { $$n = 2; 1 }; print defined $v ? "v" : "died", " $x\n";},
    q{use strict; my $n = $ENV{NOPE} // [1]; my $v = eval { $$n = 1; 1 }; print defined $v ? "v" : "died", " ", ref($n), "\n";},
    q{no strict; my $n = "name"; my $v = eval { $$n = 3; 1 }; our $name; print defined $v ? "v" : "died", " $name\n";},
    q{use strict; my $n = {a => 1}; $$n = 1; print "alive\n";},
    q{use strict; my $n = sub { 7 }; my $c = \&$n; print $c->(), ref($c), ($c == $n ? "same" : "diff"), "\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}
# NEVER A WRONG ANSWER where the stamp does not say the kind: an undef, or a
# Str stamp that may be undef (`$ENV{K}`), stays refused by name; a call of
# perl's stub is refused by name.
for my $src (
    q{use strict; my $r; my @l = @$r; print "alive\n";},
    q{use strict; sub f { } my $n = $ENV{NOPE}; local $n->{a} = 1; print "alive\n";},
    q{use strict; my $n = 5; my $c = \&$n; print ref($c), "\n"; my $v = eval { $c->(); 1 }; print defined $v ? "v" : "died: $@";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    ok( $v eq 'SAME' || $v eq 'REFUSED', "perl's answer or refused by name: $src" ) or diag "$v $why";
}

done_testing;
