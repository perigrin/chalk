# ABOUTME: what the last list assignment gave a variable is known by its name, in the sub that made it:
# ABOUTME: another sub's variable of the same name, read after a list assignment there, is its own.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::TapDiff;

for my $case (
    [ 'a scalar kept in memory, after a list assignment of others', <<'P' ],
sub f { my ($v, $w) = @_; return "$v$w" }
sub g { my $v = shift; my $r = \$v; my ($p, $q) = (3, 4); return "$v$p$q$$r" }
print f(8, 9), " ", g(5), "\n";
P
    [ 'made by a list assignment of values', <<'P' ],
sub f { my ($v, $w) = (split /,/, $_[0]); return "$v$w" }
sub g { my $v = $_[0] + 1; my $r = \$v; my ($p, $q) = (split /,/, "3,4"); return "$v$p$q$$r" }
print f("8,9"), " ", g(5), "\n";
P
    [ 'the caller called while its own is being made', <<'P' ],
sub inner { my ($v, $w) = (split /,/, $_[0]); return "$v$w" }
sub outer { my ($v, $x) = (split /,/, "1,2"); my $i = inner("8,9"); my ($p) = (split /,/, "7,6"); return "$v$x$i$p$v" }
print outer(), "\n";
P
    [ 'a class with no fields of its own, two parents up', <<'P' ],
use experimental 'class';
class P { method m { "p" } method n { $self->m } } class Q :isa(P) { method m { "q" } } class R :isa(Q) { }
print P->new->n, Q->new->n, R->new->n, ref(R->new), "\n";
P
) {
    my ($name, $src) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh "use 5.42.0;\n$src";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare( $pl, inc => [ 'lib', 't/lib' ] );
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}: perl=$r->{perl}{out} chalk=@{[ $r->{llvm}{out} // q() ]}";
}

done_testing;
