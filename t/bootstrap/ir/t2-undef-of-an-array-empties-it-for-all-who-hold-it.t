# ABOUTME: `undef @a` and `undef %h` empty the array or hash itself: a sub, a reference and an interpolation after it see that.
# ABOUTME: A `local` at the file's own level is undone before an END block reads it, and holds the old value till then.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub same ( $name, $src ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n$src\n";
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

# stops(name, src, says): T2 refuses it by name as it runs
sub stops ( $name, $src, $says ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file(q{.pl});
    print $fh "use v5.42;\n$src\n";
    close $fh;
    like( Chalk::CodeGen::Harness::TapDiff->compare($pl)->{llvm}{err}, $says, $name );
}
my $G = q{package G { sub new ($c, $n) { return bless { n => $n }, $c } sub DESTROY ($s) { print "-$s->{n} " } } };

same 'an array, interpolated'   => 'our @k = (3); undef @k; print "k@k ", scalar(@k), "\n";';
same 'a hash'                   => 'our %k = (3, 4); undef %k; print "k", join( ",", %k ), "\n";';
same 'one a sub reads'          => 'our @k = (3); sub f { print "f@k\n" } undef @k; f();';
same 'one a sub empties'        => 'our @k = (3); my @l = (4); sub f { undef @k; undef @l; return } f(); print "f@k@l\n";';
same 'a `my` a sub shares'      => 'my @k = (3); sub f { print "f@k\n" } undef @k; f(); push @k, 4; f();';
same 'one a reference leads to' => 'our @k = (3); my $r = \@k; undef @k; print "k@$r\n"; push @k, 5; print "@$r\n";';
same 'through a reference'      => 'sub f ($r) { undef @$r; return scalar @$r } my @z = (1, 2); print f( \@z ), "<@z>\n"; my %h = ( a => [1, 2] ); undef @{ $h{a} }; print scalar( @{ $h{a} } ), "\n";';
same 'looped over and copied'   => 'our @k = (3); undef @k; for my $x (@k) { print "x$x\n" } my @c = @k; print "c@c\n";';
same 'in an arm'                => 'our @k = (3); my @l = (4); undef @k if @ARGV == 0; if (@ARGV) { print "x" } else { undef @l } print "c@k@l\n";';
same 'in a loop'                => 'our @k = (3); for ( 1, 2 ) { undef @k; push @k, $_ } print "c@k\n";';
same 'its value'                => 'our @k = (3); sub f { undef @k } print defined( f() ) ? "d" : "u", "\n";';

same 'local, END'         => 'our %h = ( d => 1 ); local $h{d} = 2; print "a$h{d}\n"; END { print "E$h{d}\n" }';
same 'delete local, END'  => 'our %h = ( d => 1 ); delete local $h{d}; print "a\n"; END { print "E", scalar( keys %h ), "\n" }';
same 'local, an object'   => $G . 'my %h = ( d => G->new(1) ); local $h{d} = G->new(2); print "a ";';
same 'delete, an object'  => $G . 'my %h = ( d => G->new(1) ); delete local $h{d}; print "a ", scalar( keys %h );';

# (perl loses what a DESTROY stores into the array being emptied)
same 'the array as a DESTROY sees it' => 'our @k; package X { sub DESTROY ($s) { print "X", scalar(@main::k), " " } } @k = ( bless( {}, "X" ), 3 ); @k = (); print "k@k\n"; @k = ( 3, bless( {}, "X" ) ); @k = ( 1, 2, 3 ); print "k@k\n";';
stops 'an array it stores in' => 'our @k; package X { sub DESTROY ($s) { push @main::k, 7 } } @k = ( bless {}, "X" ); @k = ( 1, 2 ); print "k@k\n";', qr/a DESTROY stored into the array or hash being emptied/;
stops 'a hash it stores in'   => 'our %k; package X { sub DESTROY ($s) { $main::k{z} = 7 } } $k{a} = bless {}, "X"; %k = (); print "k", %k, "\n";',  qr/a DESTROY stored into the array or hash being emptied/;

done_testing;
