# ABOUTME: a value read through a read pinned as a version of its own (a loop test's
# ABOUTME: `$x->{control_in}`) waits for that read -- not made early at a later store.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (loader-checks-a-place.t, Chalk::IR::Serialize::
# WireInvariant::check, L7): a read resting on `$x->{control_in}` -- pinned on
# the chain in the loop's test, a memory version of its own -- was taken as
# made, and made at the call after the loop, before the loop's Phi: refused
# "(Phi)". (The case is WireInvariant's own code, cut down by bisection.)

sub tap ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $src; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $src = <<'PERL';
use v5.42; use experimental "class";
class WI {
    my %SUB_CALL = map { $_ => 1 } qw(direct method dynamic_method indirect);
    my %STORE    = map { $_ => 1 } qw(EntryWrite CellWrite Delete ElemRestore MakeCell);

    # _rethrow_edges(\@nodes, \%by, $gap): L7's part outside an eval (design B1).
    method _rethrow_edges( $nodes, $by, $gap ) {
        my $f   = sub ( $x, $k ) { ( $x->{fields} // {} )->{$k} };
        my %succ;
        push $succ{ $_->{control_in} }->@*, $_ for grep { defined $_->{control_in} } @$nodes;
        # (the nodes on an Exc's edge, in order, to where it ends)
        my $edge = sub ($x) {
            my ( @c, %seen );
            for ( my @s = ( $succ{ $x->{id} } // [] )->@*; @s == 1 && !$seen{ $s[0]{id} }++; @s = ( $succ{ $s[0]{id} } // [] )->@* ) { push @c, $s[0] }
            return @c;
        };
        my @exc = grep { $_->{op} eq 'Exc' } @$nodes;
        # (an Exc is an eval's by where its edge goes, into a catch: a die in a
        # sort block inlined in an eval carries no eval_id)
        my %into_catch = map { ( $_ => 1 ) } grep { defined && !ref } map { ( $_->{inputs} // [] )->@* }
            grep { $_->{op} eq 'Region' && $f->( $_, 'catch' ) } @$nodes;
        my $to_catch = sub ($x) { my @c = $edge->($x); $into_catch{ @c ? $c[-1]{id} : $x->{id} } };
        for my $u ( grep { $_->{op} eq 'Unwind' && $f->( $_, 'rethrow' ) } @$nodes ) {
            my $x = $by->{ $u->{inputs}[0] // '' };
            $gap->( 'L7', $u, 'is a rethrow not of its own edge\'s Exc' )
                unless $x && $x->{op} eq 'Exc' && grep { $_ == $u } $edge->($x);
        }
        for my $x ( grep { !$to_catch->($_) } @exc ) {
            my @c = $edge->($x);
            $gap->( 'L7', $x, 'is outside an eval and its way out ends in no rethrow' )
                unless @c && $c[-1]{op} eq 'Unwind' && $f->( $c[-1], 'rethrow' ) && ( $c[-1]{inputs}[0] // -1 ) == $x->{id};
        }
        return;
    }

    # check($name, $graph): the graph $name of a v2 wire ({ nodes => [...] }).
    method check( $name, $g ) {
        my $ns    = $g->{nodes} // [];
        my @nodes = sort { $a->{id} <=> $b->{id} } ref $ns eq 'HASH' ? values $ns->%* : $ns->@*;
        my %by    = map { ( $_->{id} => $_ ) } @nodes;
        my $gap   = sub ( $rule, $n, $why ) { die "GAP: wire invariant $rule: $name: $n->{op}#$n->{id} $why\n" };
        my $say   = sub ($id) { my $x = $by{ $id // '' }; $x ? "$x->{op}#$id" : 'nothing' };
        my $memphi  = sub ($x) { $x && $x->{op} eq 'Phi' && ( $x->{fields} // {} )->{memory} };
        my $version = sub ($id) {
            my $x = $by{ $id // '' } or return 0;
            return $x->{op} eq 'MemStart' || $memphi->($x) || $x->{mem_out};
        };
        for my $c ( grep { $_->{op} eq 'Region' && ( $_->{fields} // {} )->{catch} } @nodes ) {
            for my $in ( grep { defined } ( $c->{inputs} // [] )->@* ) {
                my ( $x, %seen ) = ( $by{$in} );
                $x = $by{ $x->{control_in} // '' } while $x && $x->{op} ne 'Exc' && defined $x->{control_in} && !$seen{ $x->{id} }++;
                $gap->( 'L7', $c, 'has a way in (' . $say->($in) . ') no Exc leads to' ) unless $x && $x->{op} eq 'Exc';
            }
        }
        $self->_rethrow_edges( \@nodes, \%by, $gap );

        return;
    }
}
my @n = ( { id => 1, op => 'Exc' }, { id => 2, op => 'X', control_in => 1 }, { id => 3, op => 'Y', control_in => 4 }, { id => 4, op => 'Y', control_in => 3 },
          { id => 5, op => 'Unwind', control_in => 2, inputs => [1], fields => { rethrow => 1 } },
          { id => 6, op => 'Region', fields => { catch => 1 }, inputs => [2] } );
WI->new->check( "x", { nodes => \@n } ); print "ok\n";
PERL

my $r = tap($src);
is $r->{verdict}, 'SAME', 'WireInvariant::check\'s L7 loop, then a call' or diag $r->{why} // explain $r;

done_testing;
