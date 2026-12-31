# ABOUTME: s///r of a value that no variable holds, with a replacement made at each run (s/M(.*)/N$1/r), takes that
# ABOUTME: value: not whatever else waits beside it, as the other side of a comparison or an earlier item of a list.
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
my $NAME = q[my sub name ($t) { return $t } my @t = ( 'U', 'M[I]' );];
same 'alone' => <<"EOP";
$NAME for my \$t (\@t) { my \$r = name(\$t) =~ s/M(.*)/N\$1/r; say \$r }
EOP
same 'an earlier item waits beside it' => <<"EOP";
$NAME for my \$t (\@t) { say join '|', name(\$t) =~ s/M(.*)/N\$1/r, \$t; say join '|', \$t, name(\$t) =~ s/M(.*)/N\$1/r, 'z' }
EOP
same 'one side of a comparison, in a statement with an if' => <<"EOP";
$NAME for my \$t (\@t) { my \@o; push \@o, 'differ' if name(\$t) =~ s/M(.*)/N\$1/r ne join '|', split /x/, \$t; say scalar \@o }
EOP
same 'the other side' => <<"EOP";
$NAME for my \$t (\@t) { say \$t . '=' . ( name(\$t) =~ s/M(.*)/N\$1/r ) . '=' . \$t }
EOP
same 'an element, and one in a dereference' => <<"EOP";
my \%h = ( a => 'M1', b => 'U' ); my \$r = \\\%h;
for my \$k (qw(a b)) { say join '|', 'x', \$h{\$k} =~ s/M(.*)/N\$1/r, \$r->{\$k} =~ s/(.)\\z/<\$1>/r, \$h{\$k} }
EOP
same 'one after another' => <<"EOP";
$NAME for my \$t (\@t) { say join '|', 'x', \$t, name(\$t) =~ s/M/m/r =~ s/(m)/<\$1>/r }
EOP
same 'a variable in it, and a literal one as before' => <<"EOP";
$NAME my \$v = 'V'; for my \$t (\@t) { say join '|', 'x', name(\$t) =~ s/M/\$v/r, name(\$t) =~ s/M/a\$v/r, name(\$t) =~ s/M/L/r }
EOP
done_testing;
