# ABOUTME: What a sub returns, an argument list holds or sprintf is given may be a list whose length
# ABOUTME: only the run knows: an array or a hash read whole is its elements, or its count, by the caller.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::TapDiff ();

while ( my $line = <DATA> ) {
    chomp $line;
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use experimental 'class';\n$line\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $line or diag $r->{why};
}

done_testing;

__DATA__
my @l = (1, 2); my $n = 3; my @u; push @u, sprintf("%s in %s (%s)", $n, @l); print "@u\n";
class S { field $name :param; field $class :param; field $on :param; method t { "$name$class$on" } } class M { method for_class ($n) { return "<$n>" } } my $m = M->new; print S->new( name => "x", class => $m->for_class("main"), on => true )->t, "\n";
sub f ($g) { my %map; for my $k (sort keys %$g) { $map{$k} = $g->{$k} + 1 } return %map } my %m = f({ a => 1, b => 2 }); print join(",", map { "$_$m{$_}" } sort keys %m), "\n";
sub f ($m) { my $ns = $m->{n} // []; return ref $ns eq "HASH" ? values %$ns : @$ns } my @a = f({ n => [1, 2] }); my @b = f({ n => { a => 7 } }); print "@a|@b|", scalar(f({ n => [4, 5, 6] })), "\n";
my $t = sub ($n) { return $n->{i}->@[ 0 .. ( $n->{t} // 1 ) - 1 ] if $n->{op} eq "A"; return ( $n->{i}[0] ) if $n->{op} eq "B"; return () }; for my $o (qw(A B C)) { for my $x ( grep { defined && !ref } $t->({ op => $o, i => [5, 6], t => 2 }) ) { print "$o$x " } } print "\n";
sub f ($c, $h, $a) { return $c ? %$h : @$a } print join(",", sort(f(@$_))), ";", scalar(f(@$_)), "\n" for [1,{a=>1,b=>2},[7,8,9]],[0,{a=>1,b=>2},[7,8,9]];
sub f ($c, $h, $a) { return @$a } print join(",", sort(f(@$_))), ";", scalar(f(@$_)), "\n" for [1,{a=>1,b=>2},[7,8,9]],[0,{a=>1,b=>2},[7,8,9]];
sub f ($c, $h, $a) { return %$h } print join(",", sort(f(@$_))), ";", scalar(f(@$_)), "\n" for [1,{a=>1,b=>2},[7,8,9]],[0,{a=>1,b=>2},[7,8,9]];
our %g = (x => 1, y => 2); our @g = (3, 4); sub f ($c, $h, $a) { return $c ? %g : @g } print join(",", sort(f(@$_))), ";", scalar(f(@$_)), "\n" for [1,{a=>1,b=>2},[7,8,9]],[0,{a=>1,b=>2},[7,8,9]];
sub f ($c, $h, $a) { my %k = %$h; my @k = @$a; return %k if $c; return @k } print join(",", sort(f(@$_))), ";", scalar(f(@$_)), "\n" for [1,{a=>1,b=>2},[7,8,9]],[0,{a=>1,b=>2},[7,8,9]];
class O { field %h = (q => 1); field @a = (5, 6); method m ($c) { $c ? %h : @a } } my $o = O->new; print join(',', sort($o->m($_))), ';', scalar($o->m($_)), qq{\n} for 0, 1;
sub f ($c, $h, $a) { return $c && %$h } print join(",", sort(f(@$_))), ";", scalar(f(@$_)), "\n" for [1,{a=>1,b=>2},[7,8,9]],[0,{a=>1,b=>2},[7,8,9]];
sub f ($c, $h, $a) { my %e; return $c ? %e : $a } print scalar(my @x = f($_, {}, 1)), scalar(f($_, {}, 1)), qq{\n} for 0, 1;
class O { field %h = (q => 1); field @a = (5, 6); field $s = [3]; method a { @a } method h { return %h } method s { $s } method b ($c) { return @a if $c; return 9 } method k ($c) { return %h if $c; return @a } } my $o = O->new; print join(",", $o->a, $o->h, $o->s->@*, $o->b(1), $o->b(0), $o->k(1), $o->k(0)), ";", join(",", scalar($o->a), scalar($o->h), scalar($o->b(1)), scalar($o->k(1)), scalar($o->k(0))), "\n";
sub two { return (1, 2) } sub none { return } my @l = (7, 8, 9); print sprintf("%s-%s-%s|", "a", two()), sprintf("%s%%%s%s|", @l), sprintf("%d %s", none(), 5, 6), "\n"; printf "%s:%s:%s\n", @l; print sprintf("%*d|%s%s", 5, @l), "\n";
class S { field $a :param; field $c :param = "d"; method t { "$a$c" } } sub two { return (1, c => 2) } sub one { return 5 } print S->new( a => two() )->t, S->new( a => one(), c => one() )->t, "\n"; my $o = eval { S->new( a => scalar(two()), zz => one() ) }; print $@ ? "died\n" : "no\n";
sub two { return (1, c => 2) } sub j { "[@_]" } print j( a => two() ), "\n";
class S { field $a :param; field $c :param = "d"; method t { "$a$c" } } sub two { return (1, c => 2) } my @x = (1, c => 2); print S->new( a => two() )->t, "\n";
class S { field $a :param; field $c :param = "d"; method t { "$a$c" } } class M { method two { return (1, c => 2) } } my $m = M->new; print S->new( a => $m->two )->t, "\n";
sub g { return (4, 5) } sub f { my @l = (1, 2, 3); return g() if $_[0]; @l } my @a = (f(0), f(1)); print "@a", scalar(f(0)), scalar(f(1)), "\n";
sub f ($x) { return ($x, 5) if $x; return g() } sub g { return 7 } print join(",", f(1), f(0)), scalar(f(1)), scalar(f(0)), "\n";
sub f { my @l = (1,2); return ( 3, @l ) } sub g ($c) { my @l = (4, 5); return ( 3, map { $_ + 1 } @l ) if $c; return } print join(",", f(), g(1)), ";", scalar(f()), "\n";
class C { field $a :param; field @l = ($a, 2); field %h = map { $_ => 1 } @l; method k { join ",", sort keys %h } } print C->new( a => 5 )->k, "\n";
