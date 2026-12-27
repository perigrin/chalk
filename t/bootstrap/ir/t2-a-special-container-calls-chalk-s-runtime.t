# ABOUTME: A program's wire only names a container's metaclass: its Impl class is chalk's runtime,
# ABOUTME: built once (Runtime/Impl.ll), never linked into the program; one it does not name is dropped.

use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Pipeline ();
use Chalk::CodeGen::Harness::LLI;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found" unless -f "$SON/B/SoN.pm";
my $LLI = Chalk::CodeGen::Harness::LLI->lli;

sub run ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    my $wire = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ( $graphs, $mop ) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ( [ 'main::__PROGRAM__', $g->returns->[0] ] ) };
    my ( $units, undef, $mop, $err ) = Chalk::CodeGen::Pipeline->new->run_detail( $wire, $select, program_mode => 1 );
    my $u = ( $units // [] )->[0] // {};
    my $out;
    if ( $u->{ll} ) {
        my ( $lf, $llp ) = Chalk::Test::Temp->file('.ll');
        binmode $lf, ':utf8';
        print $lf $u->{ll};
        close $lf;
        $out = qx(FOO=bar timeout 20 $LLI $llp);
    }
    return { err => $err, unit => $u, mop => $mop, out => $out, perl => scalar qx(FOO=bar $^X $pl) };
}

for my $case (
    [ '$$',   'Chalk::Impl::PROCESS_ID', q{my $p = $$; print $p == $$ ? "same\n" : "differs\n";} ],
    [ '%SIG', 'Chalk::Impl::SIG',        q{$SIG{USR1} = "IGNORE"; print exists $SIG{USR1} ? "set\n" : "unset\n";} ],
    [ '%ENV', 'Chalk::Impl::ENV',        q{print $ENV{FOO} // "none", "\n";} ],
) {
    my ( $name, $class, $src ) = @$case;
    ( my $fn = "\@fi_${class}_FETCH" ) =~ s/::/_/g;
    my $r = run($src);
    is $r->{err}, undef, "$name: the wire loads";
    ok( ( $r->{unit}{path} // '' ) eq 't2', "$name: lowers through T2" ) or diag explain $r->{unit};
    ok( !( $r->{mop} && $r->{mop}->for_class($class) ), "$name: $class is not linked into the program's MOP" );
    my $defs = () = ( $r->{unit}{ll} // '' ) =~ /^define \S+ %Slot \Q$fn\E\(/mg;
    is $defs, 1, "$name: its FETCH is the runtime's, defined once";
    is $r->{out}, $r->{perl}, "$name: perl's output";
}

# A PROGRAM NAMING NO SPECIAL CONTAINER carries none of their code.
my $r = run(q{print "hi\n";});
unlike( $r->{unit}{ll} // '', qr/\@fi_Chalk_Impl_/, 'a program with no special container: no Impl function' );

# A PROGRAM WITH A CLASS OF A RUNTIME CLASS'S NAME (chalk compiling itself):
# its functions are its own, the runtime's are named apart (`@fi_`).
$r = run(q{use v5.42; use experimental "class"; class Chalk::MOP::Class { field $n :param; method name { $n } } print Chalk::MOP::Class->new( n => 3 )->name, "\n";});
is $r->{out}, $r->{perl}, 'a class of the program named as a runtime class: its own functions';

done_testing;
