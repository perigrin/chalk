# ABOUTME: A slice a foreach, map or grep aliases makes each element it names exist (a vivifying
# ABOUTME: Slice from B::SoN): the array grows, the hash gains the keys, as under perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (tools/self-host.pl:
# `grep {defined} @fail[ 0 .. ( $next || 10 ) - 1 ]`).

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; my @f = (1, 2); my $n = 5; my @g = grep { defined } @f[0 .. $n - 1]; say scalar(@f), " ", scalar(@g);}, 'a grep over an array slice grows the array' ],
    [ q{use v5.36; my @f = (1, 2); my $n = 5; my $c = 0; for (@f[0 .. $n - 1]) { $c++ } say scalar(@f), " $c";}, 'a foreach over one' ],
    [ q{use v5.36; my %h = (a => 1); my @k = grep { 1 } qw(a b c); my @x = map { $_ // 0 } @h{@k}; say join(",", sort keys %h), " @x";}, 'a map over a hash slice makes the keys' ],
    [ q{use v5.36; my @f = (1, 2, 3); my $n = 2; my @g = grep { defined } @f[0 .. $n - 1]; say scalar(@f), " @g";}, 'elements already there: nothing grows' ],
);

for my $case (@same) {
    my ( $src, $name ) = @$case;
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
