# ABOUTME: The exit status: an uncaught die ends with $! (else $? >> 8, else 255), and an END block reads and
# ABOUTME: sets $?. T2 dropped the stores and ended every die with 255: `open(...) or die` gave 255 for 2.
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

my $no = 'open(my $f, "<", "/nonexist")';
same 'a failed open or die'      => $no . ' or die "x\n";';
same 'and its message'           => $no . ' or die "x: $!\n";';
same 'a die long after'          => $no . '; my @a = sort (3, 1, 2); print "@a\n"; die "y\n";';
same 'a failed -e'               => 'print "none\n" unless -e "/nonexist"; die "y\n";';
same 'after an open that worked' => 'open(my $f, "<", "/etc/passwd"); die "y\n";';
same 'a write to one'            => 'open(my $f, ">", "/dev/null"); print $f "a"; close $f; die "y\n";';
same 'no error'                  => 'print "a\n"; die "x\n";';
same '$! stored'                 => '$! = 5; die "x\n";';
same '$? stored'                 => '$! = 0; $? = 512; die "x\n";';
same '$! before $?'              => '$! = 7; $? = 512; die "x\n";';
same 'a local $! over'           => $no . '; { local $! = 3; } die "x\n";';
same 'locals of all three'       => 'sub f { local ($@, $!, $?); eval { die "q\n" }; 1 } ' . $no . '; f(); die "x\n";';
same 'a local $? over'           => '{ local $? = 768; print "a\n"; } $! = 0; die "x\n";';
same 'a qx that failed'          => '$! = 0; my $s = `false`; $! = 0; die "x\n";';
same 'END sets it'               => 'END { $? = 4 } print "a\n";';
same 'END sets more than a byte' => 'END { $? = 300 } print "a\n";';
same 'END sets it after a die'   => 'END { $? = 0 } $! = 0; die "x\n";';
same 'END reads it'              => 'END { print "e$?\n" } exit 3;';
same 'END reads a die\'s'        => 'END { print "e$?\n" } $! = 0; die "x\n";';
same 'END reads and sets'        => 'END { print "s$?\n"; $? = 7 } exit 3;';
same 'END reads none'            => 'END { print "s$?\n" } print "a\n";';
same 'END on its value'          => 'END { $? = 1 if !$? } print "a\n";';
same 'two of them'               => 'END { print "a$?\n" } END { print "b$?\n"; $? = 2 } exit 1;';
same '$? stored, no die'         => '$? = 5; print "$?\n";';
done_testing;
