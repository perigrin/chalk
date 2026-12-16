# ABOUTME: a class's new is its constructor from the wire (K::new, built from its MOP): fields, params,
# ABOUTME: defaults and ADJUST, a parent's first, per object -- B::SoN -> chalk -> lli == perl.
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

my $USE = qq{use v5.42; use experimental "class";\n};
for my $case (
    [ q{class E { }
print ref(E->new), "\n";
}, 'an empty class' ],
    [ q{class G { method hi { "hi" } }
print G->new->hi, "\n";
}, 'a method' ],
    [ q{class P { field $x :param; field $y :param = 5; method s { $x + $y } }
print P->new(x => 1)->s, P->new(x => 1, y => 2)->s, "\n";
}, 'params and a default' ],
    [ q{class A { field @a = (1, 2); field %h = (k => 3); method n { scalar(@a) . $h{k} } }
print A->new->n, "\n";
}, 'array and hash defaults' ],
    [ q{class C { field $n = 0; ADJUST { $n = $n + 1 } method n { $n } }
my $p = C->new; my $q = C->new;
print $p->n, $q->n, "\n";
}, 'ADJUST runs for each object' ],
    [ q{my @log;
class Base { ADJUST { push @log, "Base" } }
class K :isa(Base) { ADJUST { push @log, "K" } }
K->new;
print "@log\n";
}, "a parent's ADJUST runs first" ],
    [ q{class F { field $a = 2; field $b = $a * 3; method b { $b } }
print F->new->b, "\n";
}, 'a default reads an earlier field' ],
) {
    my ($src, $name) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $USE, $src;
    close $fh;
    my $want = qx($^X $pl 2>/dev/null);
    my $got = eval { through_llvm_file($pl) };
    is($got, $want, "$name: perl's answer") or diag $@;
}

done_testing;
