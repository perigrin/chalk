# ABOUTME: A merge of a list call (list context) and a ?: whose arms are new lists: a fresh array, as perl
# ABOUTME: gives the list of whichever way ran -- not refused as "a phi stamped List".
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm: `my @written = $op eq
# 'Assign' ? $targets->($n) : $op eq 'Call' ? ( ... ? @$in : () ) : ...`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
use v5.36; my %w = (a => 1); my sub writes ($n) { $w{$n} // 0 } my sub _f ($n) { $n->{fields} // {} }
my @nodes = ({op=>'Assign', inputs=>[1, 9]}, {op=>'Call', fields=>{name=>'a', dispatch_kind=>'builtin'}, inputs=>[2,3]}, {op=>'Call', fields=>{name=>'b', dispatch_kind=>'builtin'}, inputs=>[4]}, {op=>'Call', fields=>{name=>'c'}, inputs=>[5]}, {op=>'X'});
sub check (@nodes) {
    my $targets = sub ($n) { ( $n->{inputs} // [] )->@[ 0 .. 0 ] };
    my $record = sub ($n) { $n->{op} eq 'Y' };
    my %m;
    for my $n ( grep { !$record->($_) } @nodes ) {
        my ( $op, $f, $in ) = ( $n->{op}, _f($n), $n->{inputs} // [] );
        my @written = $op eq 'Assign' ? $targets->($n) : $op eq 'Call' ? ( ( $f->{dispatch_kind} // '' ) ne 'builtin' || writes( $f->{name} ) ? @$in : () ) : ();
        $m{$_} = 1 for @written;
    }
    return join ",", sort keys %m;
}
say check(@nodes);
EOP
is $r->{verdict}, 'SAME', 'a list call, or a ?: of a deref and ()' or diag $r->{why} // explain $r;

$r = tap(<<'EOP');
use v5.36; my sub _f ($n) { $n->{fields} // {} }
my @nodes = ({op=>'Assign', inputs=>[1, 9]}, {op=>'Call', fields=>{name=>'a'}, inputs=>[2,3]}, {op=>'Ref', inputs=>[6]}, {op=>'X'});
sub check (@nodes) {
    my $targets = sub ($n) { ( $n->{inputs} // [] )->@[ 0 .. 0 ] };
    my $out = '';
    for my $n (@nodes) {
        my ( $op, $f, $in ) = ( $n->{op}, _f($n), $n->{inputs} // [] );
        my @written = $op eq 'Assign' ? $targets->($n) : $op eq 'Call' ? ( $f->{name} ? @$in : () ) : $op eq 'Ref' ? ( $in->[0] ) : ();
        $out .= join( ',', @written ) . ';';
    }
    return $out;
}
say check(@nodes);
EOP
is $r->{verdict}, 'SAME', 'and one scalar -- ( $in->[0] ) -- a list of one' or diag $r->{why} // explain $r;

# NEVER WRONG: a foreach aliases the scalar way (perl writes $v through it).
$r = tap(q{use v5.36; my $v = 1; my @e; for my $c (0, 1) { for my $x ( $c ? $v : @e ) { $x = 9 } } print "$v\n";});
isnt $r->{verdict}, 'DIFFERS', 'a foreach over the merge, writing its scalar way' or diag explain $r;

done_testing;
