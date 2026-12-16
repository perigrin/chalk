# ABOUTME: A followed module's file-level `my` its subs share is one variable, named by its file --
# ABOUTME: apart from the program's and another module's of one name: B::SoN -> chalk -> lli == perl.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

use Chalk::CodeGen::Pipeline ();

# The whole program through B::SoN, chalk's pipeline and lli; its stdout.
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

# A MODULE'S FILE LEXICAL (`my $DEFAULT = '/usr/bin/lli'` in Harness::LLI)
# is a location its subs share, its value at CHECK stored by the start-up
# block; B::SoN names it by the module's file. chalk kept a file lexical in
# one global per NAME, so a module's `$x` and the program's were one.
# And a global's LLVM name mapped every run of non-word characters to `_`:
# `$a::b_c` and `$a_b::c` were one global.
my $dir = Chalk::Test::Temp->dir;
sub module ( $name, $src ) {
    open my $o, '>', "$dir/$name.pm" or die $!;
    print $o "package $name;\n$src\n1;\n";
    close $o;
}
module( 'FPriv', 'my $priv = 5; my %h = (a => 1); my @l = (2, 3); sub priv { $priv } sub bump { $priv = $priv + 1; return "$h{a}@l" }' );
module( 'FOne',  'my $x = 1; sub get { $x }' );
module( 'FTwo',  'my $x = 2; sub get { $x }' );
module( 'FSref', 'my %r = (a => \\"x", b => undef); sub get { ref( $r{a} ) . ( exists $r{b} ? 1 : 0 ) . ( defined $r{b} ? 1 : 0 ) }' );
for my $case (
    [ q{use FPriv; print FPriv::bump(), " ", FPriv::priv(), "\n";}, "12 3 6\n", "a module's scalar, hash and array: their values at CHECK, stored by its sub" ],
    [ q{my $priv = 1; sub p { $priv = $priv + 10; return $priv } use FPriv; print p(), " ", FPriv::priv(), "\n";}, "11 5\n", "the program's and a module's of one name: two" ],
    [ q{use FOne; use FTwo; print FOne::get(), " ", FTwo::get(), "\n";}, "1 2\n", "two modules' of one name: two" ],
    [ q{use FSref; print FSref::get(), "\n";}, "SCALAR10\n", 'a reference to a plain value, and an undef one, in a module hash' ],
    [ q{$a::b_c = 1; $a_b::c = 2; print "$a::b_c $a_b::c\n";}, "1 2\n", 'two package scalars whose names differ only in : and _' ],
) {
    my ($src, $want, $name) = @$case;
    my $got = eval { through_llvm("use lib '$dir'; $src") };
    is($got, $want, "$name: perl's answer") or diag $@;
}

done_testing;
