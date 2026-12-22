# ABOUTME: A `my` hash or array declared outside a loop, filled in it, then captured by a closure, is
# ABOUTME: one variable for the call; one a loop renews each pass is still each pass's (refused, never wrong).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm's check: `my
# %cons; for my $n (@nodes) { push $cons{...}->@*, ... }`, then closures
# reading %cons).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(q{use v5.36; sub mk ($n) { my %cons; for my $i (1 .. $n) { push $cons{ $i % 2 }->@*, $i } my $g = sub ($k) { scalar( ( $cons{$k} // [] )->@* ) }; return $g->(0) . "," . $g->(1) } say mk(5); say mk(2);});
is $r->{verdict}, 'SAME', 'a hash filled in a loop, then captured' or diag $r->{why} // explain $r;
$r = tap(q{use v5.36; sub mk ($n) { my %cons; for my $i (1 .. $n) { push $cons{ $i % 2 }->@*, $i } my $place = sub ($k) { scalar( ( $cons{$k} // [] )->@* ) }; my $t = 0; for my $k (0, 1) { $t += $place->($k) } return $t } say mk(3); say mk(4);});
is $r->{verdict}, 'SAME', 'a hash filled in a loop, its closure first called in a later loop' or diag $r->{why} // explain $r;
$r = tap(q{use v5.36; my @subs; for my $i (1 .. 3) { my @a = ($i); push @subs, sub { $a[0] } } say join ",", map { $_->() } @subs;});
isnt $r->{verdict}, 'DIFFERS', 'one the loop renews each pass: never wrong';

done_testing;
