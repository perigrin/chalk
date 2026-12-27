# ABOUTME: A method call typed by every sub it can reach, or by its context, gives perl's answer through T2:
# ABOUTME: overrides that give different kinds of value, lists and counts, subs that die, and perl's own can.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

sub same ( $code, $why ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class';\n$code\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $why ) or diag( "$code\n" . ( $r->{why} // '' ) );
    return;
}
my $SHOW = 'my $o = $r // "undef"; print ref $o ? ref $o : $o, "\n"; return 1';
my %call = (
    scalar => "my \$r = \$x->m; $SHOW",
    list   => 'my @r = $x->m; print scalar(@r), ":", ( map { ref $_ ? ref $_ : $_ // "undef" } @r ), "\n"; return 1',
    void   => '$x->m; print "done\n"; return 1',
    sum    => 'my $r = $x->m + 1; print "$r\n"; return 1',
);
sub over ( $c, $d, $why, @want ) {
    my ( $one, $two ) = map { /^sub:/ ? "sub m { ${\ s/^sub://r } }" : "method m { $_ }" } $c, $d;
    same( "class C { method k { 7 } $one } class D { $two } " . join( ' ', map { "sub $_ (\$x) { $call{$_} }" } @want )
        . ' for my $o ( C->new, D->new ) { ' . join( ' ', map { "eval { $_(\$o) } or print 'died: ', \$@ =~ /^(\\w+)/, qq(\\n);" } @want ) . ' }', $why );
    return;
}
over( 'return 1',                   'return 2',         'two integers',             qw(scalar list void sum) );
over( 'return 1',                   'return "x"',       'an integer or a string',   qw(scalar list void) );
over( 'return 1.5',                 'return 2',         'a number or an integer',   qw(scalar list void sum) );
over( 'return 1',                   'return',           'a bare return',            qw(scalar list void) );
over( 'my @a = (4, 5, 6); return @a', 'return 2',       'an array or a value',      qw(scalar list void sum) );
over( 'return (1, "x")',            'return "y"',       'a list or a value',        qw(scalar list void) );
over( 'return $self',               'return $self',     'the object',               qw(scalar list void) );
over( 'die "no\n"',                 'return 1',         'one that always dies',     qw(scalar list void sum) );
over( 'die "no\n"',                 'die "nor\n"',      'both always die',          qw(scalar list void) );
over( 'return $self->k',            'return 1',         "another method's value",   qw(scalar list void sum) );
over( 'return [ 1 ]',               'return { a => 1 }', 'references of two kinds', qw(scalar list void) );
over( 'sub:my ($s, $y) = @_; return $y', 'return 1',    'a value with no type',     qw(scalar list void) );

same( 'class C { method a { return $self } method b { "b" } } my $c = C->new; my $d = $c->a; print $d->b, C->new->a->a->b, "\n";', 'a chain on $self' );
same( 'class A { method m { "A" } } class E :isa(A) { method m { "E" } } sub f ($x) { return $x->m } print f(A->new), f(E->new), "\n";', 'an override below' );
same( 'class A { method m { 1 } } class E :isa(A) { method m { return $self->SUPER::m . "E" } } print E->new->m, "\n";', 'SUPER' );
same( 'class C { method m { 1 } } sub f ($x, $n) { return $x->can($n) ? "yes" : "no" } print f(C->new, "m"), f(C->new, "z"), "\n";', "perl's can" );
same( 'sub f ($c) { my $r = $c->(2); return $r } print f( sub ($n) { $n * 2 } ), f( sub ($n) { "s$n" } ), "\n";', 'a code value' );
same( 'sub g { my @a = @_; return @a } sub f (@l) { my $r = g(@l); return $r } print f( 5, 6, 7 ), "\n";', "a sub's count" );
my $T = 'class T { field $n :param; my %T = ( a => T->new( n => 5 ) ); method n { return $n } sub many ( $c, $k ) { my @r = ( $T{$k} ); return @r } }';
same( "$T sub f ( \$t ) { return defined \$t ? \$t->n : 'none' } print f( T->many('a') ), \"\\n\";", 'a list of one handed to a parameter, which is a scalar' );
my $A = 'class A { method m { return 1 } method s { return $self } method x { return "v" . $self } method nn ($c = 0) { return $c ? undef : $self } }';
same( "$A my \$x = A->new; print length(\$x->x) > 5 ? 'object' : 'none', \"\\n\";", '$self made a string' );
same( "$A my \$x = A->new; my \$s = 'v' . \$x->s; print length(\$s) > 5 ? 'object' : 'none', \"\\n\";", 'what a method gives made a string' );
same( "$A my \$x = A->new; my \$s = 'v' . ( \$x->nn(1) // 'none' ); print \"\$s\\n\";", '... or a string in its place' );
same( "$A my \$x = A->new; print \$x->s == \$x ? 'same' : 'other', \"\\n\";", '... or a number' );
same( "$A my \%h = ( a => A->new ); print \$h{a}->m, \"\\n\";", 'an object in a hash' );
same( "$A my \$l = [ A->new, 2 ]; print \$l->[0]->m + \$l->[1], \"\\n\";", '... in an array beside an integer' );
same( "$A class H { field \$a; ADJUST { \$a = A->new } method go { return \$a->m } } print H->new->go, \"\\n\";", '... in a field' );
same( "$A class H { field \$a :param; method go { return 'v' . \$a->m } } print H->new( a => A->new )->go, \"\\n\";", '... in a field by its argument' );
same( 'my $c = $ENV{NOPE} // sub { return ("x", "y") }; print defined $c ? $c->(1) : "none", "\n";', 'a list from an arm, printed' );
same( 'sub f { return ("x", "y") } print $ENV{HOME} ? f() : "none", "\n"; print $ENV{NOPE} ? f() : "none", "\n";', '... or the other arm\'s one value' );
same( 'my @a = (1 .. 6); splice @a, 1, 2, 7, 8, 9; print "@a\n"; if ( @a > 3 ) { splice @a, 0, 1 } print "@a\n";', 'a builtin for its effect' );
same( 'package P; sub new { return 5 } package main; my $o = P->new; print $o + 1, "\n";', "a package's new that gives a number" );

done_testing;
