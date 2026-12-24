# ABOUTME: `my (@segs, $lit) = ()` where a closure captures both (Chalk::Regex::Graph's replacement): the array the
# ABOUTME: closure shares is stored as any `my` array is, a new one each call; made anew each pass, refused by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my sub verdict ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}
my sub same ( $name, $prog ) { my $r = verdict($prog); is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r }

same( 'Regex::Graph\'s replacement', <<'P' );
use v5.42;
sub f ($repl) {
    my ( @segs, $lit ) = ();
    $lit = '';
    my @c = split //, $repl;
    my $flush = sub { push @segs, "<$lit>" if length $lit; $lit = '' };
    for ( my $i = 0; $i <= $#c; $i++ ) {
        my $ch = $c[$i];
        if ( $ch eq '$' && $i < $#c ) { my $n = $c[ $i + 1 ]; $flush->(); push @segs, "cap$n"; $i++; next }
        $lit .= $ch;
    }
    $flush->();
    return \@segs;
}
my ( $x, $y ) = ( f('ab$1cd$2ef'), f('$1$2x') );
print join( ",", $x->@* ), " ", join( ",", $y->@* ), "\n";
P
same( 'an array taking the rest', 'use v5.42; sub f (@v) { my ($n, @r) = @v; my $add = sub ($x) { push @r, $x; $n++ }; $add->(9); return "$n:@r" } print f(1, 2, 3), " ", f(5), "\n";' );
same( 'a hash taking the rest',   'use v5.42; sub f (@v) { my ($n, %r) = @v; my $add = sub ($k) { $r{$k} = $n }; $add->("z"); return join ",", map { "$_$r{$_}" } sort keys %r } print f(1, a => 2), " ", f(5), "\n";' );
isnt( verdict('use v5.42; sub f { my @r = (1); my $n = 0; my $c = sub { scalar @r }; ($n, @r) = (7, 8, 9); return $c->() . "$n@r" } print f(), "\n";')->{verdict}, 'DIFFERS', 'assigned again after the closure is made: perl\'s answer, or refused by name' );
isnt( verdict('use v5.42; my @k; for my $i (1 .. 3) { my ($n, @r) = ($i, $i * 2); push @k, sub { "$n@r" } } print map({ $_->() . " " } @k), "\n";')->{verdict}, 'DIFFERS', 'a new one each pass, kept: never the last pass\'s' );

done_testing;
