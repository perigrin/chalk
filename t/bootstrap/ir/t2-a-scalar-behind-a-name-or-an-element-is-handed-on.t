# ABOUTME: `f($$r, g())` hands f the scalar itself, which g may store: where $r is a name
# ABOUTME: (`${"x"}`, no strict refs) and where it is an element (`${$o->{k}}`), as perl does.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::LLI;
use Chalk::CodeGen::Harness::TapDiff ();

plan skip_all => 'perl5-son not found (set PERL5_SON_LIB)' unless -f ( $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib" ) . '/B/SoN.pm';

Chalk::CodeGen::Harness::LLI->lli;

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $F = 'sub f { join ",", map { $_ // "u" } @_ }';
for my $src (
    # (by name: read after c's store, and written through)
    qq{our \$x = 1; sub c { \$x = 9; "c" } $F print f(\${"x"}, c()), "\\n";},
    qq{our \$x = 1; my \$n = "x"; sub c { \$x = 9; "c" } $F print f(\${\$n}, c()), "\\n";},
    q{our $x = 1; my $n = "x"; sub c { 2 } sub w { $_[0] = $_[1] } w(${$n}, c()); print "$x\n";},
    # (an element's: read after c's store, and written through)
    qq{my \$x = 1; my \$o = {k => \\\$x}; sub c { \$x = 9; "c" } $F print f(\${\$o->{k}}, c()), "\\n";},
    qq{my \$x = 1; my \$o = [\\\$x]; sub c { \$x = 9; "c" } $F print f(\${\$o->[0]}, c()), "\\n";},
    q{my $x = 1; my $o = {k => \$x}; sub c { 2 } sub w { $_[0] = $_[1] } w(${$o->{k}}, c()); print "$x\n";},
    # (the element given another reference by c: the scalar is the one it had)
    qq{my (\$x, \$y) = (1, 2); my \$o = {k => \\\$x}; sub c { \$o->{k} = \\\$y; "c" } $F print f(\${\$o->{k}}, c()), "\\n";},
) {
    my $r = tap("$src\n");
    is $r->{verdict}, 'SAME', $src or diag $r->{why} // explain $r;
}

done_testing;
