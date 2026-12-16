# ABOUTME: classes compiled from perl source (B::SoN's wire, its constructor graph): method
# ABOUTME: dispatch, an absent method's death, s/// in two methods, an ADJUST's read-store-read.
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

my $CLASS = "use v5.40; use experimental 'class';\n";
for my $case (
    [ 'a method call returns its value', q{class Greeter { method greet { return 42 } } print Greeter->new->greet, "\n";} ],
    [ 'an absent method dies as perl does, at run time',
        q{class Greeter { method greet { return 42 } } print "before\n"; Greeter->new->wave; print "after\n";} ],
    [ 's/// in two methods: each its own literal',
        q{class Subby { method a { my $s = "foo"; $s =~ s/o/LIT/; $s } method b { my $s = "boo"; $s =~ s/o/LIT/; $s } }
          my $o = Subby->new; print $o->a, $o->b, "\n";} ],
    [ 'an ADJUST reads a field again after storing it',
        q{class Pt { field $x :param; field $p; field $q; ADJUST { $p = $x; $x = 9; $q = $x } method sum { $p + $q } }
          print Pt->new(x => 5)->sum, "\n";} ],
    # (B::SoN makes `$self->m` of a class nothing subclasses a direct call of its method)
    [ '$self->m in a closed class: its method, in either context',
        q{class P { field $n :param = 0; method run ($j) { return $self->go($j) } method go ($j) { return ($j, $n) }
          method one { my $c = $self->go(7); return $c } }
          my @r = P->new(n => 5)->run(1); print "@r\n"; print P->new(n => 2)->one, "\n";} ],
) {
    my ($name, $src) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $CLASS, $src;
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
    ( my $we = $want->[1] ) =~ s/ at \S+ line \d+\.\n\z//;
    like( $got->[1], qr/\A\Q$we\E/, "$name: perl's message" );
}

done_testing;
