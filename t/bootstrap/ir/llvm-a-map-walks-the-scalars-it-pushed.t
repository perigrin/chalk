# ABOUTME: A map or grep over an array whose block calls an unknown callee walks B::SoN's AliasList:
# ABOUTME: the element scalars as perl pushed them. Perl's answer. B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::AuditProbe qw(run_probe);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# Found compiling chalk's lib/ (Chalk::IR::UseInfo::id and 52 more): the
# block's method may shift the array. perl walks the scalars it pushed --
# `1,2,3 left 0` -- and sees a store into one through its alias (`1,2,99`).
# Walked live, chalk printed `1,3 left 1`.
sub verdict ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return run_probe($pl);
}

my $pre = q{package O; sub new { bless {v=>$_[1]}, $_[0] } sub value { $_[0]{v} } }
    . q{sub shifter { shift @$main::r; $_[0]{v} } sub poke { $main::r->[2] = 99; $_[0]{v} } }
    . q{package main; our $r = [ O->new(1), O->new(2), O->new(3) ]; };
for my $src (
    q{my $m = "value"; print join(",", map { $_->$m() } @$r), "\n";},
    q{my $m = "shifter"; print join(",", map { $_->$m() } @$r), " left ", scalar(@$r), "\n";},
    q{my $m = "poke"; print join(",", map { ref($_) ? $_->$m() : $_ } @$r), "\n";},
    q{my $m = "value"; my @o = map { my $v = $_->$m(); $_ = $v * 10; $_ } @$r; print "@o | @$r\n";},
    q{print join(",", map { $_->{v} } grep { push @$r, { v => 9 } if $_->{v} == 1; $_->{v} > 1 } @$r), " left ", scalar(@$r), "\n";},
    q{my $m = "shifter"; my $n = map { $_->$m() } @$r; print "$n ", scalar(@$r), "\n";},
) {
    my ( $v, $why ) = verdict( $pre . $src )->@*;
    is( $v, 'SAME', "perl's answer: $src" ) or diag $why;
}

done_testing;
