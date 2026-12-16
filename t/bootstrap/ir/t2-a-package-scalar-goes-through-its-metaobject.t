# ABOUTME: a package scalar is read and written through its metaobject (docs/plans/
# ABOUTME: 2026-12-16-variables-through-the-mop.md, phase 2): a MOP load or store, never its global directly.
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
sub run_ll ($ll) {
    my ($lf, $f) = Chalk::Test::Temp->file('.ll');
    print $lf $ll;
    close $lf;
    my $out = qx($LLI $f 2>&1);
    die "lli exited " . ($? >> 8) . ": $out" if $?;
    return $out;
}
# the program's own code: the .ll without the runtime's functions (t2_*)
sub program_code ($ll) {
    return join "\n", grep { !/\Adefine internal [^@]*\@t2_/ } split /(?=^define )/m, $ll;
}

for my $case (
    [ q{our $x = 5; $x = $x + 1; print "$x\n";}, 'our $x', 'main::x' ],
    [ q{$Foo::y = "a"; $Foo::y .= "b"; print "$Foo::y\n";}, '$Foo::y', 'Foo::y' ],
) {
    my ($src, $name, $qn) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $want = qx($^X $pl 2>/dev/null);
    my $ll = eval { compile($pl) };
    ok( defined $ll, "$name compiles" ) or diag $@;
    next unless defined $ll;
    is( eval { run_ll($ll) }, $want, "$name: perl's answer" ) or diag $@;
    my $code = program_code($ll);
    ( my $g = $qn ) =~ s/([^A-Za-z0-9])/ $1 eq '_' ? '__' : sprintf('_%02X', ord $1) /ge;
    unlike( $code, qr/(?:load %Slot, %Slot\*|store %Slot [^,]+, %Slot\*) \@g_\Q$g\E\b/, "$name: no direct load or store of its global" );
    like( $code, qr/\@t2_mop_load\(/, "$name: read through its metaobject" );
    like( $code, qr/\@t2_mop_store\(/, "$name: written through its metaobject" );
    # ITS CONTAINER CARRIES ITS METAOBJECT: a %Scalar, the slot and a %Meta*
    # beside it (null: plain), its old name the slot's
    like( $ll, qr/^%Scalar = type \{ %Slot, %Meta\* \}$/m, "$name: a scalar container is a slot and its metaobject" );
    like( $ll, qr/^\@g_\Q$g\E\.s = internal global %Scalar zeroinitializer$/m, "$name: its global is a %Scalar" );
}

# A SPECIAL SCALAR'S METAOBJECT IS ITS IMPL OBJECT: read and written through
# the MOP load and store (its meta's vtable calls FETCH and STORE), never a
# method call of its own in the program's code.
for my $case (
    [ q{print $$ > 0 ? "pid\n" : "none\n";}, '$$ read' ],
    [ q{$/ = "x"; print "[$/]\n";}, '$/ written and read' ],
    # ($@ is the runtime's own error cell: a %Scalar all the same)
    [ q{eval { die "x\n" }; print "[$@]\n"; $@ = "y"; print "[$@]\n";}, '$@ written and read' ],
) {
    my ($src, $name) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $want = qx($^X $pl 2>/dev/null);
    my $ll = eval { compile($pl) };
    ok( defined $ll, "$name compiles" ) or diag $@;
    next unless defined $ll;
    is( eval { run_ll($ll) }, $want, "$name: perl's answer" ) or diag $@;
    my $code = program_code($ll);
    unlike( $code, qr/\@t2_mresolve\(/, "$name: no method call of its own" );
    like( $code, qr/\@t2_mop_load\(/, "$name: read through its metaobject" );
}

done_testing;
