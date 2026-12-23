# ABOUTME: a sub is built where its first call is met: the code T2 makes for it is the same whatever
# ABOUTME: the caller was in the middle of (settling its reads, writing a container, in an arm).
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Pipeline ();
use Scalar::Util qw(refaddr);

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# What a caller may be in the middle of, as the builder says it.
my @DOING = qw(settling writing elem_read whole_stop agg_settling through_lists alias_restore alias_refs);

my $poison = 0;
{
    no warnings 'redefine';
    my $func = \&Chalk::Target::LLVM::Builder::func;
    *Chalk::Target::LLVM::Builder::func = sub ($b, $sub, @rest) {
        return $func->( $b, $sub, @rest ) if !$poison || $b->{funcs}{ refaddr($sub) };
        local $b->@{@DOING} = (1) x @DOING;   # (wherever the builder keeps it)
        local $b->{fn}->@{@DOING} = (1) x @DOING;
        return $func->( $b, $sub, @rest );
    };
}

sub llvm ($json) {
    my $select = sub ($graphs, $mop) { [ 'main::__PROGRAM__', $graphs->{'main::__PROGRAM__'}->returns->[0] ] };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail( $json, $select, program_mode => 1 );
    return $err // ( $units->[0]{ok} ? $units->[0]{ll} : $units->[0]{err} );
}

for my $case (
    [ 'a read before a store, in the callee', <<'P' ],
my $h = { n => 7 };
sub f ($x) { my $o = $h->{n}; $h->{n} = 5; return "$o$x" }
print f(2), $h->{n}, "\n";
P
    [ 'an element read whole, in the callee', <<'P' ],
sub g ($r) { my @l = $r->{l}->@*; return scalar(@l) . "@l" }
print g({ l => [1, 2] }), "\n";
P
    [ 'a foreach over a reference\'s array', <<'P' ],
sub t ($r) { my $n = 0; for my $e ($r->@*) { $n += $e } return $n }
print t([1, 2, 3]), "\n";
P
) {
    my ($name, $src) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh "use 5.42.0;\n$src";
    close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    $poison = 0;
    my $alone = llvm($json);
    $poison = 1;
    my $amid = llvm($json);
    like $alone, qr/define i32 \@main/, "$name: lowered";
    ok $alone eq $amid, "$name: the same code from a caller in the middle of something"
        or diag $amid =~ /define i32 \@main/ ? 'other code' : $amid;
}

done_testing;
