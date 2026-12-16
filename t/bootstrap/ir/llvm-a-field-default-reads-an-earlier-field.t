# ABOUTME: a field default that reads an earlier field (`field $b = $a * 3`, a map over one) is run
# ABOUTME: on the object being built: through B::SoN -> chalk -> lli == perl, or refused by name.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

use Chalk::CodeGen::Pipeline ();

sub through_llvm ($src) {
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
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

# Perl runs a field's default with the fields before it set: the earlier
# field is this object's. Chalk refused the class ("a field default the
# producer does not model", then "not made of itself").
for my $case (
    [ q{use v5.42; use experimental "class"; class K { field $a :param = 2; field $b = $a * 3; method b { $b } } print K->new(a => 5)->b, K->new->b, "\n";}, "156\n", 'a scalar computed from a :param field' ],
    [ q{use v5.42; use experimental "class"; class K { field $l :param = []; field %r = map { ($_ => 1) } $l->@*; method has($k) { exists $r{$k} ? 1 : 0 } } my $o = K->new(l => ["a","b"]); print $o->has("a"), $o->has("z"), K->new->has("a"), "\n";}, "100\n", 'a hash mapped from an array field' ],
    [ q{use v5.42; use experimental "class"; class K { field $n :param; field @d = ($n, $n * 2); method d { join ",", @d } } print K->new(n => 4)->d, "\n";}, "4,8\n", 'an array listed from a field' ],
    [ q{use v5.42; use experimental "class"; class K { field $a :param; field $b = $a + 1; field $c = $b * 10; method c { $c } } print K->new(a => 1)->c, "\n";}, "20\n", 'a chain: each default reads the one before' ],
    [ q{use v5.42; use experimental "class"; class K { field $a :param; field $b = time - time + $a; method b { $b } } my $x = K->new(a => 1); my $y = K->new(a => 2); print $x->b, $y->b, "\n";}, "12\n", 'each object its own default' ],
) {
    my ($src, $want, $name) = @$case;
    my $got = eval { through_llvm($src) };
    if (!defined $got && $@ =~ /GAP/) { fail("$name: refused"); diag $@; next }
    is($got, $want, "$name: perl's answer") or diag $@;
}

done_testing;
