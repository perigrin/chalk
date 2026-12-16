# ABOUTME: a closure made in a loop keeps the variable of the pass that made it (B::SoN's
# ABOUTME: MakeCell fresh_each_pass): one cell per pass, as perl's renewed `my`.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

use Chalk::CodeGen::Pipeline ();

# compile($pl) -> its .ll (dies with the refusal)
sub compile ($pl) {
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) {
        my $g = $graphs->{'main::__PROGRAM__'} or return ();
        my $ret = $g->returns->[0] or return ();
        return ([ 'main::__PROGRAM__', $ret ]);
    };
    my ($units, undef, undef, $err) =
        Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    die "load: $err\n" if $err;
    die "lower: $units->[0]{err}\n" unless $units->[0]{ok};
    return $units->[0]{ll};
}
# run($cmd) -> [stdout, stderr, exit]
sub run ($cmd) {
    my ($ef, $err) = Chalk::Test::Temp->file('.err');
    close $ef;
    my $out = qx($cmd 2>$err);
    my $x = $? >> 8;
    open my $in, '<', $err or die "$err: $!";
    my $e = do { local $/; <$in> };
    return [ $out, $e, $x ];
}

for my $case (
    [ 'a foreach body', q{my @f; for my $i (1..3) { my $y = $i * 10; push @f, sub { $y } } print join(",", map { $_->() } @f), "\n";} ],
    [ 'a while body',   q{my @f; my $i = 0; while ($i < 3) { my $y = $i; push @f, sub { $y }; $i++ } print join(",", map { $_->() } @f), "\n";} ],
    [ 'a counter per pass', q{my @f; for my $i (1..2) { my $n = $i; push @f, sub { $n++ } } $f[0]->(); print $f[0]->(), $f[1]->(), "\n";} ],
    [ 'written after the closure, in its pass', q{my @f; for my $i (1..3) { my $y = 0; push @f, sub { $y }; $y = $i } print join(",", map { $_->() } @f), "\n";} ],
) {
    my ($name, $src) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $want = run("$^X $pl");
    my $ll = eval { compile($pl) };
    ok( defined $ll, "$name: compiles" ) or do { diag $@; next };
    my ($lf, $llf) = Chalk::Test::Temp->file('.ll');
    print $lf $ll;
    close $lf;
    my $got = run("$LLI $llf");
    is( $got->[0], $want->[0], "$name: perl's output" );
    is( $got->[2], $want->[2], "$name: perl's exit" );
}

done_testing;
