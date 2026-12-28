# ABOUTME: A signature's slurpy array the body never reads takes any more arguments, and a method
# ABOUTME: only a sort block calls is found: both died with perl's own message for a valid program.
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

my $SHOW = 'sub two ($n) { return ($n, 5) } sub show ($o, @r) { print "s$o "; return 1 } ';
same 'a list for an unread slurpy'      => $SHOW . 'show(two(1), 3); show(two(4)); print "\n";';
same 'more scalars than are read'       => $SHOW . 'my $i = 0; show(1, $i++, $i++); show(2); print "$i\n";';
same 'its count still checked below'    => $SHOW . 'my @none = grep { $_ > 9 } 1 .. 3; my $r = eval { show(@none); 1 }; print $r // $@, "\n";';
same 'a method a sort block alone calls' => 'package G { sub new ($c, $n) { return bless { n => $n }, $c } sub n ($s) { return $s->{n} } }
my @s = sort { $a->n <=> $b->n } ( G->new(2), G->new(1) ); print scalar(@s), $s[0]{n}, "\n";';
done_testing;
