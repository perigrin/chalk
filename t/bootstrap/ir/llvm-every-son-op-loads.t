# ABOUTME: Every node op B::SoN emits loads; a program using one prints what perl
# ABOUTME: prints through lli, or is refused naming why -- never "Unknown data node operation".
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

# THIRTEEN OPS B::SoN EMITS WERE UNKNOWN TO THE LOADER, and every program using
# one died in load before the backend could say what it lacked (119 pvm
# corpus cases, perl5-son's tools/corpus-llvm-roundtrip.pl). Each loads now;
# what the backend cannot lower yet it refuses by name.
my @cases = (
    [ Exists             => q{my %h = (a => 1); print exists $h{a} ? "y" : "n", exists $h{b} ? "y" : "n", "\n";} ],
    [ Delete             => q{my %h = (a => 1, b => 2); delete $h{a}; print join(",", sort keys %h), "\n";} ],
    [ ElemRestore        => q{our %h = (a => 1); sub f { local $h{a} = 2; print $h{a} } f(); print $h{a}, "\n";} ],
    [ EntryWrite         => q{our $g = 1; $g = 2; print "$g\n";} ],
    [ ScopeDrop          => q{package G { sub new ($c) { return bless {}, $c } sub DESTROY ($s) { print "gone\n" } } { my $g = G->new; print "in\n" } print "out\n";} ],
    [ LocalAlias         => q{sub p { print $_ } p() for (1, 2); print "\n";} ],
    [ PackageMark        => q{package Foo; print "a\n"; package main; print "ok\n";} ],
    [ Increment          => q{my $s = "az"; $s++; print "$s\n";} ],
    [ Transliterate      => q{my $s = "abc"; (my $t = $s) =~ tr/a-c/A-C/; print "$t\n";} ],
    [ TransliterateCount => q{my $s = "banana"; my $n = ($s =~ tr/a//); print "$n\n";} ],
    [ Wantarray          => q{sub w { wantarray ? "l" : "s" } my @x = w(); my $y = w(); print "$x[0]$y\n";} ],
    [ 'Chomp, ChompValue'=> q{my $s = "x\n"; my $n = chomp($s); print "$s$n\n";} ],
    [ RegexSubstCount    => q{my $s = "aaa"; my $n = ($s =~ s/a/b/g); print "$n $s\n";} ],
    [ ReadOnly           => q{my $x = 1; sub set { $_[0] = 9 } eval { set(defined $x) }; print $@ =~ /read-only/ ? "ro\n" : "rw\n";} ],
    [ AliasList          => q{package O; sub v { $_[0]{v} } package main; our $r = [ bless({v=>1}, "O"), bless({v=>2}, "O") ]; my $m = "v"; print join(",", map { $_->$m() } @$r), "\n";} ],
    [ Copy               => q{my $x = 1; sub c { $x = 9; "c" } sub g { join(",", @_) } print g($x--, c()), "\n";} ],
);
for my $case (@cases) {
    my ($op, $src) = @$case;
    my $want = do {
        my ($fh, $pl) = Chalk::Test::Temp->file('.pl');
        print $fh $src;
        close $fh;
        scalar qx($^X $pl);
    };
    my $got = eval { through_llvm($src) };
    if (defined $got) { is($got, $want, "$op: lli prints what perl prints") }
    else {
        unlike($@, qr/Unknown data node operation/, "$op: loads") or diag $@;
        like($@, qr/^(?:load|lower): .*(?:GAP|LLVM backend:)|chalk: refused at run time: /, "$op: refused, naming why") or diag $@;
    }
}

done_testing;
