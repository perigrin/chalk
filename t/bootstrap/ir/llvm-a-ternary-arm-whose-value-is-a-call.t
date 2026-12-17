# ABOUTME: A ?: arm whose value is a call, its last effect, after an element store (a vivified
# ABOUTME: argument, an element the call writes): the call's value is merged. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Found compiling chalk's lib/ (Chalk::Regex::Graph::if_: `$state{var}{$v} =
# $t == $e ? $t : $self->node(..., stamp => $state{stamp}{$v})`, the argument
# vivifying $state{stamp}). Refused before as an arm storing an element whose
# value is no constant; a call's value is made where it runs.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

for my $src (
    q{my %h; my $n = 0; sub f { ++$n . ":" . ( $_[0] // 'u' ) } for my $v (qw(a b)) { $h{$v} = $v eq 'a' ? 7 : f( $h{s}{$v} ) } print "$h{a} $h{b} ", ref $h{s}, "\n";},
    q{my %h; my $n = 0; sub f { ++$n . ":" . ( $_[0] // 'u' ) } my $v = 'b'; $h{$v} = $v eq 'a' ? 7 : f( $h{s}{$v} ); print "$h{b} ", ref $h{s}, "\n";},
    q{sub inc { $_[0]++ } my @a = (0); for my $c (1, 0) { my $x = $c ? inc($a[0]) : 5; print "$x @a\n" }},
    # (a postincrement: its value, the element read before the store, pinned
    # there -- Chalk::Regex::Graph::emit_prog's `$empty ? $state{nslots}++ : undef`)
    q{my @a = (1, 2); for my $c (1, 0) { my $x = $c ? $a[0]++ : 5; print "$x @a\n" }},
    q{my %s = (n => 3); for my $e (1, 0, 1) { my $m = $e ? $s{n}++ : undef; print $m // 'u', " $s{n}\n" }},
    # (a read through an element it vivifies -- audit W9, once u0 for perl's u1)
    q{sub g { my ($u, $c) = @_; my $l = $c ? $u->[0]{ll} : 5; print defined $l ? "d" : "u", scalar(@$u), "\n" } g([], $_) for 1, 0;},
    q{sub f { ([], $_[0]) } my ($u, $e) = f(0); my $l = !$e && $u->[0]{ok} ? $u->[0]{ll} : undef; print defined $l ? "d" : "u", scalar(@$u), "\n";},
    # (a read pinned where it stands -- Chalk::Regex::Graph::build)
    q{sub g { my ($p) = @_; my $f = $p->{tree}{t} eq 'seq' ? $p->{tree}{items}[0] : $p->{tree}; $f } my $x = { tree => { t => 'seq' } }; my $r = g($x); my $t = $x->{tree}; my $k = ref $t->{items}; my $y = g({ tree => { t => 'x' } }); print defined $r ? "d" : "u", " $k $y->{t}\n";},
) {
    my ( $v, $why ) = verdict($src)->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
