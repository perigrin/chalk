# ABOUTME: A list handed to a call or stored whole: a method's own arity checked, subs that call each other giving one value in
# ABOUTME: list context, items handed to a sub that writes its argument, `@r = f( \@r )->@*`, `\@rest`, a merge nothing reads.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

while ( my $src = <DATA> ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.t');
    print $fh "use v5.42; use experimental 'class'; $src"; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $src =~ s/\n//r or diag( $r->{why} // '' );
}
done_testing;
__DATA__
class S { method g ($p, $q) { "$p$q" } method f ($r) { $self->g(@$r) } } print S->new->f([1, 2]), "\n";
class S { method g ($p, $q) { "$p$q" } method f ($r) { my $e = eval { $self->g(@$r); 1 } ? "ok" : $@; $e } } print S->new->f([1, 2]), S->new->f([1]), S->new->f([1, 2, 3]);
class S { method g ($p, $q = 5) { "$p$q" } method f ($r) { my $e = eval { $self->g(@$r) } // $@; $e } } print S->new->f([1, 2]), S->new->f([1]), S->new->f([]), S->new->f([1, 2, 3]);
class S { method g ($p, $q) { "$p$q" } method f ($r) { $self->g(1, @$r) } } class T { method g ($p) { "T$p" } } print S->new->f([2]), T->new->g(3), "\n";
sub g ($n) { return $n ? f( [ $n - 1 ] ) : "z" } sub f ($p) { return g($p->[0]) } print f([3]), "\n";
sub g ($n, @r) { return "@r" if $n < 1; my $l = [ $n - 1, "x" ]; return f($l) } sub f ($p) { return g(@$p) } print f([3, "a"]), "\n";
sub g ($n, $r) { return "$r" if $n < 1; return f( $n - 1, "x" ) } sub f ($p, $q) { return g($p, $q) } print f(3, "a"), "\n";
sub g ($n, $r) { return "$r" if $n < 1; return f( [ $n - 1, "x" ] ) } sub f ($p) { my ($c, $d) = @$p; return g($c, $d) } print f([3, "a"]), "\n";
sub a1 ($n) { return b1($n) } sub b1 ($n) { return $n if $n < 1; my $v = a1( $n - 1 ); return $v + 5 } my @l = a1(3); print "@l", scalar( a1(2) ), "\n";
sub a1 ($n) { return b1($n) } sub b1 ($n) { my $v = $n < 1 ? 9 : a1( $n - 1 ); $v + 5 } my @l = ( a1(3), 1 ); print "@l", scalar( a1(2) ), "\n";
class S { method a1 ($n) { return $self->b1($n) } method b1 ($n) { return "z$n" if $n < 1; return $self->a1( $n - 1 ) } } my @l = S->new->a1(3); print "@l", scalar( S->new->b1(2) ), "\n";
sub g ($n, @r) { return "@r" if $n < 1; return f( [ $n - 1, "x" ] ) } sub f ($p) { return g(@$p) } print f([3, "a"]), "\n";
sub w { $_[0] .= "w" } my $o = ""; sub f (@w) { my @y = grep { $_ } @w; my @l = grep { $_ ne "x" } @y; w($_) for @l ? @l : @y; "@l|@y;" } print f("a", "x", "b"), f("x"), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my @l = grep { $_ ne "x" } @y; w($_) for @l > 1 ? ( grep { $_ ne "b" } @y ) : @l; "@l|@y;" } print f("a", "x", "b"), f("b"), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my @l = map { "$_-" } @y; my @m = grep { $_ ne "x" } @y; for ( @l > 1 ? @l : @m ) { w($_); print } "@l|@m|@y;" } print f("a", "x", "b"), f("b"), "\n";
sub w { $_[0] .= "w" } my %h = ( a => 1 ); my @o; for ( keys %h ) { w($_); push @o, $_ } print "@o|", join( ",", keys %h ), "\n";
sub w { $_[0] .= "w" } my %h = ( a => 1 ); my @o; for ( keys %h, "k$h{a}" ) { w($_); push @o, $_ } print "@o|", join( ",", keys %h ), "\n";
sub w { $_[0] .= "w" } my %h = ( a => 1 ); w( keys %h ); w( values %h ); print %h, "\n";
sub pk ($st, $k = 0) { $st->{c}[ $st->{i} + $k ] } sub gap ($st, $w) { die "GAP $w\n" } sub esc ($st) { $st->{i}++; return 7 } sub f ($st) { my @r; while (1) { my $c = pk($st) // die "end\n"; last if $c eq "]"; if ( $c eq "[" ) { $st->{i}++; next } my $lo; if ( $c eq "b" ) { $st->{i}++; my $e = pk($st) // die "bb\n"; if ( $e =~ /\A[dws]\z/ ) { push @r, [ 0, 0 ]; $st->{i}++; next } $lo = esc($st) } else { $lo = ord $c; $st->{i}++ } if ( ( pk($st) // "" ) eq "-" ) { $st->{i}++; my $h = pk($st); push @r, [ $lo, ord $h ]; $st->{i}++; next } push @r, [ $lo, $lo ] } return join ",", map { "@$_" } @r } print f( { i => 0, c => [ "a", "[", "b", "d", "b", "x", "c", "-", "e", "]" ] } ), "\n";
sub g ($r) { [ reverse @$r ] } sub f ($s) { my @r = (1, 2); @r = +( g( \@r ) )->@*; return { r => \@r } } print f(1)->{r}->@*, "\n";
sub g ($r) { [ reverse @$r ] } sub f ($s) { my @r = (1, 2); if ($s) { @r = +( g( \@r ) )->@*; } return "@r" } print f(1), f(0), "\n";
sub g ($r) { $r } sub f ($s) { my @r = (1, 2); @r = ( 0, g( \@r )->@*, $s ); return "@r" } print f(5), "\n";
sub g ($r) { +{ %$r, z => 1 } } sub f ($s) { my %r = ( a => 1 ); %r = ( g( \%r )->%*, b => $s ); return join ",", map { "$_$r{$_}" } sort keys %r } print f(5), "\n";
sub g ($r) { $r->[0] } sub f ($s) { my @r = ( [ 3, 4 ], 2 ); my $q = [ 5 ]; @$q = g( \@r )->@*; $r[0][0] = 7; return "@$q" } print f(5), "\n";
class C { field $n :param; method go { "@$n" } } sub f ($b, @n) { C->new( n => \@n )->go } print f( 4, 5, 6 ), "\n";
sub g ($r) { push @$r, 9; $r->[0] .= "g" } sub f ($b, @n) { g( \@n ); "@n$b" } my @c = ( 1, 2, 3 ); print f(@c), "@c", f( 7, 8 ), "\n";
sub f ($b, @n) { [ $b, \@n ] } my @k = map { f( $_, $_ * 2, $_ * 3 ) } 1 .. 3; push $k[0][1]->@*, "x"; print join( "|", map { "$_->[0]:$_->[1]->@*" } @k ), "\n";
sub g ($r) { shift @$r } sub f (@n) { my $s = ""; while (@n) { $s .= g( \@n ) . "," } $s } print f( 1, 2, 3 ), "\n";
sub g ($r, $x) { $x ? [ @$r ] : $r } sub f (@n) { my $r = g( \@n, 0 ); $r->[0] = "z"; my $q = g( \@n, 1 ); $q->[1] = "y"; "@n|@$q" } print f( 1, 2, 3 ), f("q"), "\n";
sub g ($r) { sub { push @$r, "c"; "@$r" } } sub f (@n) { my $c = g( \@n ); $c->(); push @n, "p"; $c->() . "/@n" } print f( 1, 2 ), f(3), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my $c = @y > 2; my @l = (5); w($_) for ( grep { $_ ne "x" } @y ), @l; "@l;" } print f("a", "x", "b"), f(1), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my $c = @y > 2; my @l = (5); for my $e ( ( grep { $_ ne "x" } @y ), @l ) { w($e) } "@l;" } print f("a", "x", "b"), f(1), "\n";
sub w { $_[0] .= "w" } sub f (@y) { my $c = @y > 2; my @l = (5); for my $e ( $c ? ( grep { $_ ne "x" } @y ) : @l ) { $e .= "z" } "@l;" } print f("a", "x", "b"), f(1), "\n";
sub w { $_[0] .= "w" } my @s; for ( map { w($_); $_ } split /,/, "a,b" ) { push @s, $_ } print "@s\n";
sub u { join "|", @_ } sub mk ($c, $n, @r) { "$c$n@r" } print u( map { /\AObject (.+)\z/ ? mk( "o", split / /, $1 ) : mk( "n", $_ ) } split /\|/, "Object A B|Int" ), "\n";
my %h = ( a => 1, b => 2 ); my @g = sort map { $_ += 5; $_ } values %h; print "@g|$h{a}$h{b}\n";
my %h = ( a => 3, b => 4 ); my ($x) = grep { defined } map { $_ > 3 ? $_ : undef } values %h; print "$x\n"; $_->[0]++ for grep { ref } values %{ $h{l} = { q => [1] } }; print $h{l}{q}[0], "\n";
sub w { $_[0] .= "w" } my $u = "a"; w($u); my %h = (b => 1, a => 2); w(sort keys %h); w(split /,/, "a,b"); sub j { $_[0] .= "!"; "@_" } print j(sort keys %h), j(reverse split /,/, "a,b"), join(",", sort keys %h), "\n";
my @a = (3, 1, 2); $_ *= 10 for sort { $a <=> $b } @a; print "@a\n"; my %h = (a => 2, b => 1); $_ .= "x" for sort values %h; print "$h{a}$h{b}\n"; $_++ for reverse @a; print "@a\n";
my %p = (x => { id => 2, n => 0 }, y => { id => 1, n => 0 }); my $c = 0; my $f = sub ($r) { $r->{n} = ++$c; $p{x}{id} = 0 }; for my $r (sort { $a->{id} <=> $b->{id} } values %p) { $f->($r); $r = { id => 7, n => $c } } print join(",", map { "$_$p{$_}{id}$p{$_}{n}" } sort keys %p), "\n";
my @a = (5, 6, 7); my @o; for my $x (sort { $b <=> $a } @a) { my $g = sub { $_ += 1 for @a }; $g->(); push @o, $x; $x = 0 } print "@o|@a\n";
my @r = (["b"], ["a"]); my @s = sort { $a->[0] cmp $b->[0] } @r; print map({ $_->[0] } @s), "\n"; sub j { join ",", @_ } print j(sort { $a <=> $b } 10, 9, 8), j(reverse 1, 2), "\n";
for my $t (1, 2) { my (@q, %seen) = (1 .. $t, 9); while (defined(my $n = shift @q)) { next if $seen{$n}++; push @q, $n - 1 if $n > 0; print $n } print "\n" }
my @all; for my $i (1 .. 3) { my ($n, @r) = ($i, 5, $i * 2); push @all, [@r]; $r[0]++; my ($k, %h) = (1, a => $i); push @all, [%h] } print join("|", map { "@$_" } @all), "\n";
my @a = (5, 6, 7); sub g { $a[$_] += 1 for 0 .. 2 } for my $x (reverse @a) { g(); print $x; $x = 0 } print "|@a\n"; @a = (5, 6, 7); for my $x (@a[2, 1, 0]) { g(); $x *= 2; g(); print "$x " } print "|@a\n";
our @a = (5, 6, 7); sub g { $a[$_] += 1 for 0 .. 2 } for my $x (reverse @a) { g(); print $x; $x = 0 } print "|@a\n"; my @p = map { $_ * 2 } @a; $_ += 1 for sort { $b <=> $a } @a, @p; print "@a|@p\n";
sub f ($r, $k) { my $o = ""; for my $x (reverse $r->@*) { $k->(); $o .= $x; $x = 0 } $o } my $r = [5, 6, 7]; print f($r, sub { $r->[$_] += 1 for 0 .. 2 }), "|@$r\n";
sub f ($sig) { my @o; for my $m (1, 2) { my @p; if ($sig && $sig->{k} eq "d") { my %by = map { $_->{i} => $_ } grep { defined $_->{i} } $sig->{p}->@*; my $max = (sort { $a <=> $b } keys %by)[-1]; @p = map { $by{$_} // { i => $_ } } 0 .. $max if defined $max; my ($sl) = grep { $_->{s} } $sig->{p}->@*; push @p, { %$sl, i => scalar @p } if $sl; } push @o, { m => $m, p => \@p } } return @o } for my $s ({ k => "d", p => [ { i => 2 }, { i => 0 }, { s => 1 } ] }, { k => "e" }) { print join(",", map { my $r = $_; $r->{m} . ":" . join "/", map { $_->{i} } $r->{p}->@* } f($s)), "\n" }
sub f ($max, $sl) { my @p; @p = map { $_ + 1 } 0 .. $max if defined $max; push @p, "s" if $sl; return \@p } print "@{f(2, 1)}|@{f(undef, 1)}|@{f(1, 0)}\n";
sub f ($max) { my @o; for my $m (1, 2) { my @p; @p = map { $_ + $m } 0 .. $max if $m == $max; push @p, "s$m"; push @o, \@p } push $o[0]->@*, "x"; @o } print join("|", map { "@$_" } f(2), f(1), f(0)), "\n";
my %w; my $f; $f = sub ($g, $seen = {}) { return $w{$g} if $w{$g}; return 0 if $seen->{$g}++; my $n = $g; $n += $f->($g - 1, $seen) if $g > 0; return $w{$g} = $n }; print $f->(4), $f->(3), "\n";
my %w; my $f; $f = sub ($g, $seen = {}) { return {} if $seen->{$g}++; my %w = (a => 1); for my $c (grep { $_ < $g } 1 .. 3) { my $x = $f->($c, $seen) // {}; $w{"$g$_"} = 1 for keys $x->%* } return \%w }; print join(",", sort keys $f->(3)->%*), "\n";
my $f; $f = sub ($g, $s = {}) { return 0 if $g < 0; return $g + $f->($g - 1, $s) }; print $f->(4), "\n";
my $n = 1; my $f = sub ($g, $s = {}) { $s->{x}++; return $g + $n }; print $f->(4), $f->(1, {}), "\n";
my $n = 1; my $f = sub ($r) { my %w = (a => $n); for my $c ($r->@*) { %w = (%w, $c->%*) } return \%w }; print join(",", map { my $x = $_; map { "$_$x->{$_}" } sort keys $x->%* } $f->([ { b => 2 }, { a => 3 } ]), $f->([])), "\n";
sub f ($r) { my %w = (a => 1); for my $c ($r->@*) { %w = (%w, $c->%*) } return \%w } my $x = f([ { b => 2 }, { a => 3 } ]); print join(",", map { "$_$x->{$_}" } sort keys $x->%*), "\n"; my $y = f([]); $y->{q} = 1; print keys(f([])->%*), "\n";
sub f ($r) { my @w = (1); for my $c ($r->@*) { @w = (@w, $c->@*) } return \@w } my $x = f([ [2], [3, 4] ]); print "@$x\n";
sub f ($r) { my @o; my %w = (a => 1); for my $c ($r->@*) { push @o, \%w if $c == 1; $o[0]{z}++ if @o; %w = (%w, $c => 1) } return @o } print join(",", map { my $x = $_; join "", map { "$_$x->{$_}" } sort keys %$x } f([ 1, 2, 1, 3 ])), "\n";
my %memo; my $f; $f = sub ($g, $s = {}) { return $memo{$g} if $memo{$g}; return {} if $s->{$g}++; my %w = ($g => 1); for my $c (1 .. $g - 1) { my $x = $f->($c + 0, $s); return $memo{$g} = { any => 1 } if $g == 5; %w = (%w, $x->%*) } return $memo{$g} = \%w }; print join(",", sort keys $f->($_)->%*), "\n" for 4, 3, 5; $memo{4}{y} = 1; print scalar keys $f->(4)->%*, "\n";
sub wr { $_[0] .= "w" if $_[1] } my %h = (a => 3, b => 1, c => 0); for my $c (sort { $a <=> $b } grep { $_ } values %h) { wr($c, 0); print $c } print "\n"; print join(",", map { $h{$_} } sort keys %h), "\n";
sub wr { $_[0] .= "w" if $_[1] } my %h = (a => 3, b => 1, c => 0); for my $c (sort grep { $_ } values %h) { wr($c, 1); print $c } print "\n"; print join(",", map { $h{$_} } sort keys %h), "\n";
my $f = sub ($r, $c) { $c->{id} + $r }; my $m = { x => { p => { id => 2, k => 1 }, q => { id => 1, k => 1 }, z => { id => 0 } } }; for my $g (sort keys $m->%*) { for my $c (sort { $a->{id} <=> $b->{id} } grep { $_->{k} } values $m->{$g}->%*) { print $f->($g eq "x", $c) } } print "\n";
sub wr { $_[0] .= "w" if $_[1] } my %h = (a => 3, b => 1, c => 0); for my $c (grep { $_ } values %h) { wr($c, 1); print length $c } print "\n"; print join(",", map { $h{$_} } sort keys %h), "\n";
my %h = (a => 3, b => 1, c => 0); for my $c (sort grep { $_ } values %h) { $c .= "w"; print length $c } print "\n"; print join(",", map { $h{$_} } sort keys %h), "\n";
my %h = (a => 3, b => 1, c => 0); for my $c (grep { $_ } values %h) { $c .= "w"; print length $c } print "\n"; print join(",", map { $h{$_} } sort keys %h), "\n";
my %h = (a => 3, b => 1); sub w { $_[0] .= "w" } for my $c (grep { $_ } values %h) { $h{a} = 9 if $h{a} eq "3"; w($c); print length $c } print "|", join(",", map { $h{$_} } sort keys %h), "\n"; my $r = { q => { x => 1 } }; $_ .= "z" for grep { $_ } values $r->{q}->%*; print $r->{q}{x}, "\n"; my @k = grep { $_ } values $r->{q}->%*; $k[0] = 5; print $r->{q}{x}, "\n";
sub f { my @a = (3, 1, 2); my %h = (k => 5, j => 4); for my $x (sort { $a <=> $b } grep { $_ > 1 } @a, values %h) { $x .= "p" } return join ",", @a, map { $h{$_} } sort keys %h } print f(), "\n";
my $o = sub ($g, $c) { $c->{id} . $g }; sub f ($by) { my @r; for my $g (sort keys $by->%*) { for my $c (sort { $a->{id} <=> $b->{id} } grep { $_->{k} } values $by->{$g}->%*) { my $t = $o->( $g, $c ) or next; $by->{$g}{new} = { id => 0, k => 1 } if $c->{id} == 2; push @r, $t } } return @r } print join(",", f({ x => { p => { id => 2, k => 1 }, q => { id => 1, k => 1 }, z => { id => 0 } } })), "\n";
our @g = (1, 2); sub h { print $_; $g[0]++; return } h() for @g; class U { field @u; method un ($n) { push @u, $n; return } method l { join ",", @u } } sub f ($c, $d) { $c->un($_) for sort +( $d->{x} // [] )->@*; return $c->l } print f(U->new, { x => [ 3, 1 ] }), "\n";
our @g = (1, 2); sub h { print $_; $g[0]++; return } h() for @g; my @l = (3, 1, 2); sub p ($i) { print $_; $l[$i] = 5; return } my $i = 0; p($i++) for sort { $b <=> $a } @l; print "@l\n"; $i = 0; p($i++) for reverse @l, 8; print "@l\n";
my @l = (3, 1, 2); sub p { $_ .= "w"; $l[2] = 9; return } p() for sort @l; print "@l\n"; p() for sort +( $l[0] ? \@l : [] )->@*; print "@l\n";
our @g = (1, 2); sub h { print $_; $g[0]++; return } h() for @g; my $r = { x => [ 3, 1, 2 ] }; sub p { print $_; $r->{x}[0] = 0; $r->{x}[1] = 7; return } sub q1 ($i) { print $i; p(); return } q1($_) for sort +( $r->{x} // [] )->@*; print "\n"; $r->{x}->@* = (3, 1, 2); q1($_) for reverse +( $r->{x} // [] )->@*; print "\n"; $r->{x}->@* = (3, 1, 2); for (sort +( $r->{x} // [] )->@*, 4) { print $_; p() } print "\n";
our @g = (1, 2); sub h { print $_; $g[0]++; return } h() for @g; sub f ($d, $s) { for (sort +( $d->{x} // [] )->@*) { push $d->{x}->@*, 0 if $d->{x}->@* < 6; $d->{x}[0] = 9; $s->($_) } return } f({ x => [ 3, 1 ] }, sub ($v) { print "$v$_ " }); print "\n";
