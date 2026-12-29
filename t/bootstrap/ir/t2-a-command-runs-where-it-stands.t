# ABOUTME: A command in backticks runs where it stands, its output read or not. B::SoN left it off the chain:
# ABOUTME: one whose output nothing read never ran, and one read later ran there.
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

same 'its output not read'     => 'my $s = `echo hi >&2`; print "a\n";';
same 'in void context'         => '`echo hi >&2`; print "a\n";';
same 'read later'              => 'my $s = `echo hi >&2; echo b`; print STDERR "a\n"; print $s;';
same 'a command made here'     => 'my $x = "echo hi >&2"; my $s = `$x`; print "a\n";';
same 'readpipe'                => 'my $s = readpipe("echo hi >&2"); print "a\n";';
same 'twice the same'          => 'my $s = `echo b >&2`; $s = `echo b >&2`; print "a\n$s";';
same 'in a loop'               => 'my $s; for (1, 2) { $s = `echo b >&2` } print "a\n";';
same 'in an arm'               => 'for my $i (0, 1) { my $s = $i ? `echo b >&2` : "n"; print STDERR "a$i\n" }';
same 'in a condition'          => 'print "y\n" if `echo b` eq "b\n"; my $z = 0; print "n\n" if $z && `echo c >&2`;';
same 'in a sub'                => 'sub f ($c) { my $o = `$c`; return 1 } print f("echo b >&2"), "\n"; print STDERR "a\n";';
same 'as an argument'          => 'print lc(`echo B`), "\n"; print STDERR "a\n";';
same 'the value of a sub'      => 'sub f { `echo b` } my $r = f(); print STDERR "a\n"; print $r;';
same 'a file it makes'         => 'my $f = "/tmp/claude-0/t2qx.$$"; `echo x > $f`; print -e $f ? "made\n" : "none\n";';
done_testing;
