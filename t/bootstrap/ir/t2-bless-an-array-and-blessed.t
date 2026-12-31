# ABOUTME: bless an array as a hash: the class in the aggregate's header (both are an %Array);
# ABOUTME: ref, blessed, method dispatch, can and isa read it there.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Pipeline ();

# run($cmd) -> [stdout, stderr, exit code]
sub run ($cmd) {
    my (undef, $ef) = Chalk::Test::Temp->file;
    my $out = qx($cmd 2>$ef);
    my $code = $? >> 8;
    my $err = do { local (@ARGV, $/) = $ef; <> } // '';
    return [ $out, $err, $code ];
}

for my $case (
    [ q{package C; sub new { my $c = shift; my $s = {}; bless $s, $c; $s } package main; my $o = C->new; print ref($o), "\n";}, 'a bless as a statement' ],
    [ q{use builtin qw(blessed); package C; sub new { bless {}, shift } package main; my $o = C->new; print blessed($o), " ", (blessed({}) // "u"), "\n";}, 'blessed' ],
    [ q{package C; sub new { bless [7], shift } sub v { $_[0][0] } package main; my $o = C->new; print ref($o), " ", $o->v, "\n";}, 'an array blessed: its class, a method on it' ],
    [ q{package C; sub new { bless [], shift } sub hi { "hi" } package D; our @ISA = ("C"); package main; my $o = D->new; print ref($o), " ", $o->hi, " ", ($o->can("hi") ? 1 : 0), " ", ($o->isa("C") ? 1 : 0), "\n";}, 'an array object: inherited method, can, isa' ],
    [ q{package C; sub new { my %a = (n => 1); bless \%a, shift } package main; my $o = C->new; my $p = C->new; $o->{n} = 5; print ref($o), " $p->{n}\n";}, 'a named hash blessed' ],
    [ q{package C; sub new { my @a = (3, 4); bless \@a, shift } sub sum { $_[0][0] + $_[0][1] } package main; my $o = C->new; push @$o, 1; print ref($o), " ", $o->sum, " ", scalar(@$o), "\n";}, 'a named array blessed' ],
    [ q{package C; our %h = (n => 2); our @l = (6); sub h { bless \%h, shift } sub l { bless \@l, shift } package main; print ref(C->h), C->h->{n}, ref(C->l), C->l->[0], "\n";}, 'a package hash and array blessed' ],
    [ q{use v5.42; package C; sub new ($class, %h) { return bless \%h, $class } sub list ($class, @l) { return bless \@l, $class } package main; my $o = C->new(a => 3); my $l = C->list(8, 9); say ref $o, $o->{a}, ref $l, $l->[1];}, 'what a signature gathers blessed' ],
    [ q{my $x = 5; my $s = @ARGV ? \$x : \my $y; $$s = 7; my %h = (a => 1); my $o = bless \%h, "C"; print ref($o), " $$s $o->{a}\n";}, 'a hash blessed in a program that reads through a reference to a scalar' ],
) {
    my ($src, $name) = @$case;
    my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    my $json = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ($graphs, $mop) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ([ 'main::__PROGRAM__', $g->returns->[0] ]) };
    my ($units, undef, undef, $err) = Chalk::CodeGen::Pipeline->new->run_detail($json, $select, program_mode => 1);
    my $ll = !$err && $units->[0]{ok} ? $units->[0]{ll} : undef;
    ok(defined $ll && $ll =~ /^; chalk T2/m, "$name: lowered through T2") or diag $err // $units->[0]{err};
    next unless defined $ll;
    my ($lf, $llp) = Chalk::Test::Temp->file('.ll');
    print $lf $ll; close $lf;
    my $got  = run("timeout 20 $LLI $llp");
    my $want = run("$^X $pl");
    is($got->[0], $want->[0], "$name: perl's output");
    is($got->[1], $want->[1], "$name: perl's message");
    is($got->[2], $want->[2], "$name: perl's exit code");
}

done_testing;
