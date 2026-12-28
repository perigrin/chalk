# ABOUTME: A file handle is closed when the last variable that holds it goes: a program that opens
# ABOUTME: thousands one after another, closing none, runs as perl runs it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

# (few files may be open at once, so that a handle left open is seen soon)
exec 'sh', '-c', 'ulimit -n 100; exec "$@"', 'sh', $^X, ( map { "-I$_" } @INC ), $0 unless $ENV{CHALK_FEW_FILES}++;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my ( undef, $F ) = Chalk::Test::Temp->file('.txt');
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

my $N = 150;
my $W = "my \$f = '$F'; my \$n = 0; ";
same 'written, one after another' => $W . "for my \$i (1 .. $N) { open my \$fh, '>', \$f or die qq{\$i: \$!\\n}; print \$fh qq{l\$i\\n} } open my \$r, '<', \$f or die; print scalar <\$r>;";
same 'by a sub'                   => $W . "sub w (\$i) { open my \$fh, '>', \$f or die qq{\$i: \$!\\n}; print \$fh qq{l\$i\\n}; return } w(\$_) for 1 .. $N; print -s \$f, qq{\\n};";
same 'read, one after another'    => $W . "open my \$w, '>', \$f or die; print \$w qq{a\\nb\\n}; close \$w; for my \$i (1 .. $N) { open my \$fh, '<', \$f or die qq{\$i: \$!\\n}; \$n += length(<\$fh>) } print qq{\$n\\n};";
same 'left by a die'              => $W . "for my \$i (1 .. $N) { eval { open my \$fh, '>', \$f or die qq{\$i: \$!\\n}; print \$fh 'x'; die qq{out\\n} } ; die \$@ if \$@ ne qq{out\\n} } print -s \$f, qq{\\n};";
same 'handed to a sub'            => $W . "sub put (\$h, \$t) { print \$h \$t; return } for my \$i (1 .. $N) { open my \$fh, '>', \$f or die qq{\$i: \$!\\n}; put(\$fh, 'ab') } print -s \$f, qq{\\n};";
same 'given by a sub'             => $W . "sub to { open my \$fh, '>', \$f or die qq{\$!\\n}; return \$fh } for my \$i (1 .. $N) { my \$h = to(); print \$h 'abc' } print -s \$f, qq{\\n};";
same 'held by an object'          => $W . "package L { sub new (\$c, \$f) { open my \$fh, '>', \$f or die qq{\$!\\n}; return bless { fh => \$fh }, \$c } sub put (\$s, \$t) { my \$h = \$s->{fh}; print \$h \$t; return } } for my \$i (1 .. $N) { L->new(\$f)->put('abcd') } print -s \$f, qq{\\n};";
same 'still held: not closed'     => $W . "my \$k; { open my \$fh, '>', \$f or die; \$k = \$fh; print \$fh 'a' } print \$k 'b'; my \@l = (\$k); \$k = undef; my \$h = \$l[0]; print \$h 'c'; close \$h or die; print -s \$f, qq{\\n};";
same 'closed by hand, twice'      => $W . "open my \$w, '>', \$f or die; print \$w qq{a\\nb\\n}; close \$w; open my \$fh, '<', \$f or die; my \$l = <\$fh>; my \$one = close(\$fh) ? 'y' : 'n'; my \$two = close(\$fh) ? 'y' : 'n'; print \$l, \$one, \$two, qq{\\n};";
same 'many reads of a long file'  => $W . "open my \$w, '>', \$f or die; print \$w qq{line \$_ } . ( 'x' x 50 ) . qq{\\n} for 1 .. 5000; close \$w; open my \$fh, '<', \$f or die; while (my \$l = <\$fh>) { \$n += length \$l } print qq{\$n\\n};";
same 'into a scalar'              => "for my \$i (1 .. 50) { open my \$fh, '>', \\my \$buf or die; print \$fh qq{l\$i}; close \$fh; print \$buf if \$i > 48 } print qq{\\n};";
done_testing;
