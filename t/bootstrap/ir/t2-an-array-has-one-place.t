# ABOUTME: A `my` array or hash written in place is made once, above all that uses it: before an if whose
# ABOUTME: arm pushes onto it, before a loop it owes nothing to, in the pass of one that hands it round.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

for my $src (
    <<~'P',
    use v5.42; sub f ($c) { my @a = ( $c + 1, 2 ); if ($c) { push @a, 3 } return "@a" } print f(0), "|", f(4), "\n";
    P
    <<~'P',
    use v5.42; sub f ($c, $r) { my %h = ( a => $r->{x} . "!", b => 2 ); if ($c) { $h{c} = 3 } else { delete $h{b} } return join ",", map { "$_$h{$_}" } sort keys %h } print f(0, { x => 1 }), "|", f(4, { x => 5 }), "\n";
    P
    <<~'P',
    use v5.42; sub f ($n) { my @out = ( $n * 2 ); for my $i ( 1 .. $n ) { my @in = ( $i + 1 ); push @in, 7 if $i > 1; push @out, "@in" } return "@out" } print f(0), "|", f(3), "\n";
    P
    <<~'P',
    use v5.42; sub f ($n) { my @w = ( $n + 1 ); while ( my $x = shift @w ) { print $x; push @w, $x - 1 if $x > 1; } my @p; for my $i ( 1 .. 3 ) { push @p, $i; if ( $i == 2 ) { @p = ( $i * 10 ) } } return "@p" } print f(2), "\n";
    P
    <<~'P',
    use v5.42; my $e = eval { my @a = ( scalar(@ARGV) + 5, 2 ); die "x\n" if @a > 5; if (@a) { push @a, 1 } print "@a"; 1 }; my @k = ( $e + 1 ); for my $i ( 1, 2 ) { push @k, $i if $e } print "@k\n";
    P
    <<~'P',
    use v5.42; sub f ($c) { my $x = $c; my @a = ( $x . "a" ); $x = 9; if ($c) { push @a, $x } else { unshift @a, 0 } return "@a$x" } print f(0), "|", f(4), "\n";
    P
    <<~'P',
    use v5.42; my ( %h, @o ) = ( a => 1 ); for my $e ( 1 .. 3 ) { my @p; if ( $e > 1 ) { @p = () } push @p, $e; push @o, scalar @p } print "@o\n";
    P
    <<~'P',
    use v5.42; my @p = (0); my @o; for my $i ( 1 .. 4 ) { push @p, $i; push @o, scalar @p; if ( $i % 2 ) { @p = () } } print "@o\n";
    P
    <<~'P',
    use v5.42; my ( $r, @o ) = ( 0 ); my @a = (1); my $i = 0; while ( $i < 4 ) { push @a, $i; $i++; if ( $i == $r ) { @a = (2); last } } print "@a\n";
    P
    <<~'P',
    use v5.42; my @a = (1); my @b = (2); my @o; for my $i ( 1 .. 4 ) { push @a, $i; my @l = $i % 2 ? @a : @b; push @o, scalar @l; push @b, @a if $i == 2 } print "@o\n";
    P
    <<~'P',
    use v5.42; my @o; for my $j ( 1 .. 2 ) { my @a = (1); for my $i ( 1 .. 3 ) { push @a, $i; if ( $i == 2 ) { @a = () } } push @o, scalar @a } print "@o\n";
    P
    <<~'P',
    use v5.42; my @o; for my $e ( 1 .. 4 ) { my %h; if ( $e > 1 ) { %h = () } $h{$e} = 1; push @o, scalar keys %h } print "@o\n";
    P
    <<~'P',
    use v5.42; my @o; my $i = 0; while (1) { my @p = (9); if ( $i > 1 ) { @p = () ; } while ( @p < 3 ) { push @p, $i } push @o, @p; last if ++$i > 3 } print "@o\n";
    P
) { my $r = tap($src); is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r }

done_testing;
