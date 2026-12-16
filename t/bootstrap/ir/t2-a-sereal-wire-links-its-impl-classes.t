# ABOUTME: A Sereal wire is linked like a JSON one: a program that uses $$ or %SIG gets
# ABOUTME: their Impl classes compiled in, and one that uses neither gets nothing.

use 5.42.0;
use utf8;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::Impl ();
use Chalk::Sereal::Decoder ();
use Chalk::CodeGen::Pipeline ();
use Chalk::CodeGen::Harness::LLI;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found" unless -f "$SON/B/SoN.pm";

sub wire ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src;
    close $fh;
    return Chalk::Sereal::Decoder->new->decode( scalar qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null) );
}

# The link works on the decoded wire, whatever encoded it: it reads the
# metaclass each container names, never the wire's text.
my $plain = wire(q{print "hi\n";});
my @before = sort keys $plain->{methods}->%*;
is_deeply [ sort keys Chalk::Impl::link_wire($plain)->{methods}->%* ], \@before, 'a program with no special container links nothing';
ok( ( grep { /\AChalk::Impl::PROCESS_ID::FETCH\z/ } keys Chalk::Impl::link_wire( wire(q{print $$ > 0 ? "y\n" : "n\n";}) )->{methods}->%* ),
    'one that reads $$ links Chalk::Impl::PROCESS_ID' );
ok( ( grep { /\AChalk::Impl::SIG::FETCH\z/ } keys Chalk::Impl::link_wire( wire(q{$SIG{USR1} = "IGNORE";}) )->{methods}->%* ),
    'one that uses %SIG links Chalk::Impl::SIG' );

# THROUGH THE PIPELINE: a Sereal wire of a program that reads $$ lowers and
# runs as perl runs it -- linked, not refused for a metaobject it lacks.
{
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh q{my $p = $$; print $p == $$ ? "same\n" : "differs\n";};
    close $fh;
    my $wire   = qx($^X -I$SON -MO=-q,SoN,sereal $pl 2>/dev/null);
    my $select = sub ( $graphs, $mop ) { my $g = $graphs->{'main::__PROGRAM__'} or return (); ( [ 'main::__PROGRAM__', $g->returns->[0] ] ) };
    my ( $units, undef, undef, $err ) = Chalk::CodeGen::Pipeline->new->run_detail( $wire, $select, program_mode => 1 );
    is $err, undef, 'the Sereal wire loads';
    my $u = ( $units // [] )->[0];
    ok $u && $u->{ok} && ( $u->{path} // '' ) eq 't2', 'and lowers through T2' or diag explain $u;
    if ( $u && $u->{ll} ) {
        my ( $lf, $llp ) = Chalk::Test::Temp->file('.ll');
        binmode $lf, ':utf8';
        print $lf $u->{ll};
        close $lf;
        my $LLI = Chalk::CodeGen::Harness::LLI->lli;
        is scalar qx(timeout 20 $LLI $llp), scalar qx($^X $pl), "perl's output";
    }
}

done_testing;
