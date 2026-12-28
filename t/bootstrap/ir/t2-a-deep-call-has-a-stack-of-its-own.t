# ABOUTME: A sub that calls itself 200,000 deep runs as perl runs it, whatever the shell's stack limit,
# ABOUTME: and one that never stops ends with a named stop: under lli and in a native build.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::Native;
use Chalk::CodeGen::Harness::TapDiff ();

sub file_of ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return $pl;
}

# run_of($command) -> (stdout and stderr, exit), its stack limit a small one
sub run_of ($cmd) {
    my $out = qx(ulimit -s 1024; $cmd 2>&1);
    return ( $out, $? & 127 ? 128 + ( $? & 127 ) : $? >> 8 );
}

my $DEEP = <<'P';
use v5.42;
no warnings 'recursion';
sub f ($n) { return $n ? 1 + f( $n - 1 ) : 0 }
sub g ($l) { return ref $l ? 1 + g( $l->[0] ) : 0 }
my $l = 0;
$l = [$l] for 1 .. 200_000;
say f(200_000), " ", g($l);
exit 3;
P

my $ENDLESS = <<'P';
use v5.42;
no warnings 'recursion';
sub f ($n) { return 1 + f($n) }
say "before";
say f(1);
P

my $STOP = "chalk: refused at run time: subs called too deep for the stack (1 GB)\n";

for ( [ 'deep', $DEEP, "200000 200000\n", 3 ], [ 'endless', $ENDLESS, "before\n$STOP", 255 ] ) {
    my ( $name, $src, $want, $exit ) = @$_;
    my $ll = Chalk::CodeGen::Harness::TapDiff->ll_of( file_of($src) );
    my %bin = ( lli => "$LLI $ll", native => Chalk::CodeGen::Harness::Native->build($ll) );
    for my $how ( sort keys %bin ) {
        my ( $got, $code ) = run_of( $bin{$how} );
        is( $got,  $want, "$name, $how: what it prints" );
        is( $code, $exit, "$name, $how: its exit" );
    }
}

# A STORE THROUGH A BAD ADDRESS IS NOT A DEEP CALL: it still ends by its signal.
{
    my $ll   = Chalk::CodeGen::Harness::TapDiff->ll_of( file_of(qq{use v5.42; say "x"; exit 0;\n}) );
    my $text = do { local ( @ARGV, $/ ) = $ll; <> };
    is( $text =~ s/(\@program\(i32 %argc, i8\*\* %argv\) \{\nentry0:\n)/$1  store volatile i8 1, i8* inttoptr (i64 16 to i8*)\n/, 1, 'a bad store put in' );
    my ( $fh, $bad ) = Chalk::Test::Temp->file('.ll');
    binmode $fh, ':utf8';
    print $fh $text;
    close $fh;
    my ( $got, $code ) = run_of( Chalk::CodeGen::Harness::Native->build($bad) );
    is( $code, 139, 'a bad store ends by SIGSEGV' );
    unlike( $got, qr/too deep/, '...and is not called a deep call' );
}

done_testing;
