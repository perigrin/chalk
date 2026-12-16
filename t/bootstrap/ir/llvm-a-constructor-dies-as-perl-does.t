# ABOUTME: a class's constructor (K::new, from its MOP on the wire) dies as perl's does: a missing
# ABOUTME: required :param, a param no field takes -- at the caller's file and line, caught by eval.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

use Chalk::CodeGen::Pipeline ();

sub through_llvm_file ($pl) {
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
    my ($lf, $ll) = Chalk::Test::Temp->file('.ll');
    print $lf $units->[0]{ll};
    close $lf;
    my $out = qx($LLI $ll 2>&1);
    die "lli exited " . ($? >> 8) . ": $out" if $?;
    return $out;
}

for my $case (
    [ qq{use v5.42; use experimental "class";\nclass K { field \$x :param; }\neval { K->new };\nprint "[\$@]";\n}, 'a required :param missing' ],
    [ qq{use v5.42; use experimental "class";\nclass Base { field \$id :param; }\nclass K :isa(Base) { field \$x :param = 1; }\neval { K->new(x => 2) };\nprint "[\$@]";\n}, "a parent's required :param missing" ],
    [ qq{use v5.42; use experimental "class";\nclass K { field \$x :param = 1; }\neval { K->new(y => 2) };\nprint "[\$@]";\n}, 'a param no field takes' ],
    [ qq{use v5.42; use experimental "class";\nclass K { field \$x :param = 1; method x { \$x } }\nprint K->new(x => 7)->x, K->new->x, "\\n";\n}, 'no death: a param given, then its default' ],
) {
    my ($src, $name) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $want = qx($^X $pl 2>/dev/null);
    my $got = eval { through_llvm_file($pl) };
    is($got, $want, "$name: perl's answer") or diag $@;
}

done_testing;
