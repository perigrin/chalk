# ABOUTME: A hash an element of which was referred to (\$h{k}, $h{k} //= V) finds its keys by its index, as any other:
# ABOUTME: as fast with many keys, and right after a delete, a local and a whole assign.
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
    my $from = time;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    # (a walk takes 40 s here, the index 1)
    cmp_ok( time - $from, '<', 15, "$name: quick" ) if $name =~ /\Amany keys/;
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}
same 'many keys, each kept by a sub that returns the element' => <<'EOP';
use feature 'class'; no warnings 'experimental::class';
class Kept {
    field $bits :param :reader;
    my %KEPT;
    my sub of ($set) { return $KEPT{"key $set"} //= __PACKAGE__->new( bits => $set ) }
    sub made ( $class, $set ) { return of($set) }
    method join ($other) { return of( $bits | $other->bits ) }
    sub count ($class) { return scalar keys %KEPT }
}
my $n = 0;
$n += Kept->made($_)->bits for 1 .. 100_000;
$n += Kept->made($_)->join( Kept->made(1) )->bits for 1 .. 100_000;
say $n, ' ', Kept->count;
EOP
same 'many keys, and a reference to one element' => <<'EOP';
my %h; my $n = 0; my $r = \$h{one};
for my $i ( 1 .. 100_000 ) { $h{"key $i"} = $i }
for my $i ( 1 .. 100_000 ) { $n += $h{"key $i"} }
say $n, ' ', scalar keys %h;
EOP
same 'a delete, a store after it, a local, and all of it assigned' => <<'EOP';
my %h = map { ( "k$_" => $_ ) } 1 .. 40;
my $r = \$h{k7}; $$r = 'seven';
my $look = sub ($at) { say $at, ': ', join ' ', scalar( keys %h ), map { $h{$_} // 'none' } qw(k1 k7 k20 k39 k40 new) };
$look->('made');
delete $h{k20}; $look->('one gone');
delete @h{qw(k1 k40)}; $h{new} = 'n'; $look->('two gone, one new');
$$r = 7; delete $h{k7}; $$r = 'lost'; $look->('the one referred to');
%h = map { ( "k$_" => -$_ ) } 1 .. 39; $look->('assigned');
my $s = \$h{new}; $$s = 'made by it'; $look->('made by a reference');
%h = (); $look->('empty');
EOP
same 'a local of one element' => <<'EOP';
our %g = map { ( "k$_" => $_ ) } 1 .. 40; my $r = \$g{k9};
sub look { say join ' ', scalar( keys %g ), map { $g{$_} // 'none' } qw(k9 k10 other) }
sub f { local $g{k9} = 'in'; local $g{other} = 'too'; look() }
f(); look(); $$r = 'by it'; look();
EOP
done_testing;
