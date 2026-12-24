# ABOUTME: a captured variable read before a call of the closure that writes it, in a loop, is read before the
# ABOUTME: call: `$t += $x; $inc->()` -- its memory version is no value it waits for.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my sub same ( $name, $prog ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

my $c = 'my $x = 0; my $inc = sub { $x++ };';
same( 'a sum (audit probe fak37)', "$c my \$t = 0; for (1 .. 3) { \$t += \$x; \$inc->() } print \"\$t \$x\\n\";" );
same( 'a string (xxl18)',          "$c my \$s = ''; for (1 .. 3) { \$s .= \$x; \$inc->() } print \"\$s\$x\\n\";" );
same( 'over an array',             "$c my \@l = (5, 6, 7); my \$t = 0; for (\@l) { \$t += \$x * \$_; \$inc->() } print \"\$t \$x\\n\";" );
same( 'through a `my`',            "$c my \$t = 0; for (1 .. 3) { my \$y = \$x; \$inc->(); \$t += \$y } print \"\$t \$x\\n\";" );
same( 'under a my iterator',       "$c my \$t = 0; for my \$i (1 .. 3) { \$t += \$x * \$i; \$inc->() } print \"\$t \$x\\n\";" );
same( 'in an arm',                 "$c my \$t = 0; for (1 .. 4) { if (\$_ % 2) { \$t += \$x; \$inc->() } else { \$t += 10 * \$x; \$inc->() } } print \"\$t \$x\\n\";" );
same( 'a read after the call too', "$c my \$t = 0; for (1 .. 3) { \$t += \$x; \$inc->(); \$t += 100 * \$x } print \"\$t \$x\\n\";" );
same( 'nested loops',              "$c my \$t = 0; for (1 .. 2) { for (1 .. 2) { \$t += \$x; \$inc->() } \$t += \$x; \$inc->() } print \"\$t \$x\\n\";" );
same( 'an array the closure pushes to', 'my @l; my $add = sub { push @l, 1 }; my $t = 0; for (1 .. 3) { $t += @l; $add->() } print "$t ", scalar(@l), "\n";' );

done_testing;
