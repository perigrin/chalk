# ABOUTME: a sub whose last statement is a value of its caller's context (a match, keys, a call) after an
# ABOUTME: early return gives perl's list in list context and its scalar in scalar context.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND BY THE WHOLE SUITE (corpus/curly's collatz) and by a probe beside it:
# B::SoN gives such a sub's Return two merges, the list's and the scalar's, a
# way of both the one value. T2 read the match in the list's as one value: `1`
# for perl's `a b`, `1` for the two keys.
my $CALL = q{ for my $n (1 .. 4) { my @l = c($n); my $s = c($n); print scalar(@l), " @l|"; if (defined $s) { print "$s\n" } else { print "undef\n" } }};
my $W    = q{sub w { return wantarray ? (7, 8, 9) : "s" } };
for my $case (
    [ q{sub c ($n) { return if $n == 1; "ab" =~ /(a)(b)/ }}, 'a match' ],
    [ q{sub c ($n) { return if $n == 1; "ab" =~ /x/ }}, 'a match that fails' ],
    [ q{sub c ($n) { return if $n == 1; if ($n == 2) { "ab" =~ /(a)(b)/ } else { "x" =~ /y/ } }}, 'a match in each arm' ],
    [ q{sub c ($n) { return if $n == 1; if ($n == 2) { my %h = (a => 1); keys %h } else { 3 } }}, 'keys, or one value' ],
    [ q{sub c ($n) { return if $n == 1; if ($n % 2 == 0) { c($n / 2) } else { c(3 * $n + 1) } }}, 'collatz\'s shape: a call of itself in each arm' ],
    [ $W . q{sub c ($n) { return if $n == 1; if ($n == 2) { w() } else { my $z = 1; w() } }}, 'a call reading wantarray in each arm' ],
    [ $W . q{sub c ($n) { return (4, 5) if $n == 1; if ($n == 2) { w() } else { "x" } }}, 'a list written out returned early' ],
    [ q{sub h ($r) { die "x\n" if $r == 2; return wantarray ? (4, 5) : "s" } sub c ($n) { return if $n == 1; if ($n == 4) { h(1) } else { eval { h($n) } } }}, 'an eval in an arm, one that dies' ],
    [ q{sub c ($n) { return if $n == 1; return $n == 2 && "ab" =~ /(a)(b)/ }}, 'a choice of a value and a match' ],
    [ $W . q{sub c ($n) { my @a = (3, 4, 5); return @a if $n == 1; w() }}, 'an array returned early: its count' ],
    [ q{sub c ($n) { return (7, 8) if $n == 1; return wantarray ? (4, 5) : "s" }}, 'wantarray\'s choice of a list written out' ],
    [ q{sub c ($n) { my @a = (4, 5); return if $n == 1; return wantarray ? @a : "s" }}, 'wantarray\'s choice of an array' ],
    [ q{sub c ($n) { my @a = (4, 5); return 1 if $n == 1; return wantarray ? @a : $a[0] }}, 'the same beside one value' ],
    [ q{sub c ($n) { my @a = (4, 5); return 1 if $n == 1; return $n == 2 ? @a : () }}, 'an array or nothing: its count, or undef' ],
    [ q{sub c ($n) { return if $n == 1; return $n > 2 ? (4, 5) : () }}, 'a list written out or nothing' ],

) {
    my ($src, $name) = @$case;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; $src$CALL\n"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // '', "\n", $r->{llvm}{out} // '', "want\n", $r->{perl}{out} // '';
}

done_testing;
