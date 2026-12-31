# ABOUTME: A sub called in void context gives nothing back: the values of its `return ($a, $b)` go as perl's do,
# ABOUTME: its own variables first, then what the statement made, the last one first. T2 kept the last item longest.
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
my $D = 'package D { sub new { my ($c, $n) = @_; bless { n => $n }, $c } sub DESTROY { print "$_[0]{n} " } } ';
my %case = (
    'its own variables'         => 'sub f { my $a = D->new("a"); my $b = D->new("b"); return ($a, $b) } f(); print "| ";',
    'what the statement made'   => 'sub f { return (D->new("a"), D->new("b"), D->new("c")) } f(); print "| ";',
    'both'                      => 'sub f { my $x = D->new("x"); return ($x, D->new("t"), D->new("u")) } f(); print "| ";',
    'both, in three contexts'   => 'sub f { my $x = D->new("x"); return ($x, D->new("t"), D->new("u")) } f(); print "| "; { my @l = f(); print scalar(@l), " " } print "| "; { my $s = f(); print "$s->{n}. " } print "| ";',
    'what calls gave'           => 'sub g { D->new($_[0]) } sub f { return (g("a"), g("b"), g("c")) } f(); print "| ";',
    'an element and a variable' => 'sub f { my %h = (a => D->new("a")); my $z = D->new("z"); return ($h{a}, $z) } f(); print "| ";',
    'one held elsewhere'        => 'our $k; sub f { my $a = D->new("a"); my $b = $k = D->new("b"); return ($a, $b) } f(); print "| "; undef $k; print "| ";',
    'in three contexts'         => 'sub f { my $a = D->new("a"); my $b = D->new("b"); return ($a, $b) } f(); print "| "; { my @l = f(); print scalar(@l), " " } print "| "; { my $s = f(); print "$s->{n}. " } print "| ";',
    'handed on void by a tail'  => 'sub f { my $a = D->new("a"); my $b = D->new("b"); return ($a, $b) } sub g { f() } g(); print "| "; { my @l = g(); print "in " } print "| ";',
);
same( "$_, given in void context", "$D $case{$_} print \"end\\n\";" ) for sort keys %case;
done_testing;
