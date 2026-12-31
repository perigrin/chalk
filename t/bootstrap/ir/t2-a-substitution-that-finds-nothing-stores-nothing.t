# ABOUTME: An s/// or tr that matches nothing leaves its variable as it was: undef stays undef and a number a
# ABOUTME: number. T2 stored the text that was searched, so undef became an empty string without a word.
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

same 's/// on undef' => <<'EOP';
no warnings;
my sub show ($v) { say defined $v ? "[$v]" : 'undef' }
my $n = $ARGV[0]; my $c = $n =~ s/a/b/; show($n); show($c);
my $m = $ARGV[0]; $m =~ s/(a)/<$1>/; show($m);
my $e = $ARGV[0]; $e =~ s/(a)/uc $1/e; show($e);
my $g = $ARGV[0]; $g =~ s/a/b/g; show($g);
my $w = $ARGV[0]; 1 while $w =~ s/^(\d+)(\d{3})/$1,$2/; show($w);
my $y = $ARGV[0]; $y =~ s/^/x/; show($y);
my $r = $ARGV[0]; my $s = $r =~ s/a/b/r; show($r); show($s);
EOP
same 'tr on undef' => <<'EOP';
no warnings;
my sub show ($v) { say defined $v ? "[$v]" : 'undef' }
my $t = $ARGV[0]; my $c = $t =~ tr/a/b/; show($t); show($c);
my $d = $ARGV[0]; $d =~ tr/a//d; show($d);
EOP
same 'with /r, of undef, a number and a reference' => <<'EOP';
no warnings;
my sub show ($v) { say defined $v ? ref $v ? 'a reference' : "[$v]" : 'undef' }
for my $x ( $ARGV[0], 5, 1.5, 'cab', [1] ) {
    my $s = $x =~ s/q/b/r; $s =~ s/\(.*// if defined $s; show($s);
    my $t = $x =~ tr/q/b/r; $t =~ s/\(.*//; show($t);
}
EOP
same 'one that matches, and one that does not, by turns' => <<'EOP';
my sub show ($v) { say defined $v ? "[$v]" : 'undef' }
for my $x ('banana', 'cherry', '') { my $y = $x; $y =~ s/an/AN/; show($y); $y =~ s/N/n/g; show($y); $y =~ tr/a-c/A-C/; show($y) }
my $long = 'x' x 50; for my $i (1 .. 3) { $long =~ s/x/$i/; $long =~ s/q/$i/ } say $long;
my $num = 1234567.5; $num =~ s/a/b/; say $num + 1;
EOP
done_testing;
