# ABOUTME: A constant is a sub of its package: can() finds it, a method call reaches it, and a reference to it runs.
# ABOUTME: B::SoN sent none for it, so can() said no and the call died.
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

same q{can finds it} => <<'EOP';
package F { use constant x => 3; use constant l => ( 5, 9 ); use constant none => (); sub new { bless {}, shift } }
say F->new->can($_) ? "$_ y" : "$_ n" for qw(x l none new nope);
EOP
same q{a method call gives its value} => <<'EOP';
package F { use constant x => 3; use constant t => "x\x{e9}"; use constant l => ( 5, 9 ); use constant none => (); use constant u => undef; sub new { bless {}, shift } }
my $o = F->new; my $n = $o->l; my @none = $o->none; my $gone = $o->none; my $m = 'x';
say join ' ', $o->x, length $o->t, $n, $o->l, scalar(@none), defined $gone ? 1 : 0, defined F->u ? 1 : 0, $o->$m, F->can('x')->();
EOP
same q{before a parent's, and by a child} => <<'EOP';
package Top { sub x { 'top' } } package Kid { our @ISA = ('Top'); use constant x => 3 } package Low { our @ISA = ('Kid') }
say Kid->x, Low->x, Top->x;
EOP
same q{main's} => <<'EOP';
use constant FR => 0.1; use constant BIG => 18446744073709551615; use constant HUGE => -9**9**9;
my $r = \&FR; say join ' ', main->FR, main->BIG, main->HUGE, $r->();
EOP

done_testing;
