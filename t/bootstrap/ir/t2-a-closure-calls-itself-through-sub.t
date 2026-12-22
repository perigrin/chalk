# ABOUTME: A closure calling itself through __SUB__ (`__SUB__->(...)`): its own code value, the same
# ABOUTME: cells -- what it captured -- as perl's current sub.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm: `$in_arm = sub (
# $n, $d = 0 ) { ... __SUB__->( $_->[0], $d + 1 ) ... }`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my @same = (
    [ q{use v5.36; my $k = 10; my $f = sub ($n) { $n <= 0 ? $k : $n + __SUB__->($n - 1) }; say $f->(4); $k = 1; say $f->(2);}, 'a closure reading a capture, calling itself' ],
    [ q{use v5.36; my $count = 0; my $walk = sub ($d) { $count++; __SUB__->($d - 1) if $d > 0; return $count }; say $walk->(3); say $count;}, 'one writing a capture as it recurses' ],
    [ q{use v5.36; my %kids = (a => [qw(b c)], b => ['d']); my $depth = sub ($n, $d = 0) { my @k = ( $kids{$n} // [] )->@*; my $m = $d; for my $c (@k) { my $x = __SUB__->($c, $d + 1); $m = $x if $x > $m } $m }; say $depth->('a');}, 'calling itself in a loop, a default argument' ],
);
for my $case (@same) {
    my ( $prog, $name ) = @$case;
    my $r = tap($prog);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
