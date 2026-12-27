# ABOUTME: `f() && !g()` where f returns a list but is called in scalar context: the merge is of two
# ABOUTME: scalars (f's count, g's truth), whatever stamp B::SoN gives it -- as perl reads it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Loader/WireReads.pm: `next if
# $place->($n) && !$sub_call->( $op, $f )`, $place a closure giving a grep).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(q{use v5.36; my %c = (1 => [1], 2 => [2, 3], 3 => [1, 2]); my $place = sub ($n) { grep { $_ > 1 } ( $c{$n} // [] )->@* }; my $sc = sub ($n) { $n == 3 }; for my $n (1 .. 4) { next if $place->($n) && !$sc->($n); print $n } print "|"; for my $n (1 .. 4) { my $v = $place->($n) && !$sc->($n); print defined $v ? "[$v]" : "[u]" } print "\n";});
is $r->{verdict}, 'SAME', 'a list-giving closure called for its truth, && a negation' or diag $r->{why} // explain $r;

# (the closure's value a merge of its returns, a list to a list's caller:
# `$c` was typed a list with it, and `$c && grep` read a false $c as an array)
$r = tap(q{use v5.42; sub f ($h, @l) { my $p; $p = sub ($n) { return undef unless $n; if ($n =~ /^z/) { my $c = $h->{z} or return undef; return "t" if $c eq "t"; return __SUB__->($c) } return $n eq "y" ? undef : "y" }; for my $k (1) { my $c; if ($h->{a}) { $c = $p->($h->{c}) } elsif ($h->{b}) { $c = "o" } next unless $c && grep { $_ > $k } @l; print "$c " } } f({ c => "", a => 1 }, 5, 6); f({ a => 1, c => "x" }, 1, 2); f({ a => 1, c => "y" }, 4); f({ a => 1, c => "z", z => "" }, 4); f({ a => 1, c => "z", z => "t" }, 4); f({ b => 1 }, 4); print "\n";});
is $r->{verdict}, 'SAME', 'a scalar call whose sub merges its returns, && a grep' or diag $r->{why} // explain $r;

done_testing;
