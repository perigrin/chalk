# ABOUTME: A `my` only a followed module's file-level code uses is that file's, not the main line's:
# ABOUTME: its BEGIN block is lowered, while a program's BEGIN touching a main-line `my` is still refused.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use File::Temp qw(tempdir);
use Chalk::CodeGen::Harness::LLI;
use Chalk::CodeGen::Harness::TapDiff;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# chalk's own BuiltinTable.pm: `for ( [...], ... ) { my ( $col, $rows ) = @$_; ... }`.
# $col and $rows, untagged, were taken for the program's own, and every
# program loading that module was refused.
my $dir = tempdir( CLEANUP => 1 );
sub put ( $name, $src ) { open my $o, '>', "$dir/$name" or die $!; print $o $src; close $o; return "$dir/$name" }
put( 'OwnTable.pm', <<'M' );
package OwnTable;
use v5.36;
my %facts = ( lc => { type => 'Str' }, push => {} );
for ( [ arity => { lc => 1, push => 2 } ], [ io => { push => 3 } ] ) {
    my ( $col, $rows ) = @$_;
    $facts{$_}{$col} = $rows->{$_} for sort keys %$rows;
}
my ( $p, $q ) = ( 4, 5 );
our $sum = $p + $q;
sub fact ( $n, $c ) { $facts{$n}{$c} // 'none' }
1;
M
sub verdict ($src) { return Chalk::CodeGen::Harness::TapDiff->compare( put( 'p.pl', $src ), inc => [$dir] ) }

for my $src (
    q{use OwnTable; print OwnTable::fact("push", "io"), OwnTable::fact("lc", "arity"), OwnTable::fact("lc", "io"), "\n";},
    q{my ($col, $rows, $p) = (7, 8, 9); use OwnTable; print "$col$rows$p $OwnTable::sum\n";},
) {
    my $r = verdict("use lib '$dir'; $src\n");
    is $r->{verdict}, 'SAME', "perl's answer: $src" or diag $r->{why};
}
my $r = verdict("my \$x; BEGIN { \$x = 5 } print \$x // 'u', \"\\n\";\n");
is $r->{verdict}, 'REFUSED', "a program's BEGIN storing a main-line `my`: refused";
like $r->{why}, qr/a BEGIN block reading or writing a lexical of the main program/, '... by name';
done_testing;
