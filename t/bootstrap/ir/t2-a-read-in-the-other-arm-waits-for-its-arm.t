# ABOUTME: A read through a reference in one arm of an if, waiting at a version, is left to its arm
# ABOUTME: when a call in the other arm settles the reads before it -- perl never reads it on that path.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

# FOUND SELF-HOSTING (lib/Chalk/IR/Serialize/WireReads.pm, check's %mutated:
# `$op eq 'Assign' ? $targets->($n) : $op eq 'Call' ? ( ... ? @$in : () )`).

my sub tap ($prog) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh $prog; close $fh;
    return Chalk::CodeGen::Harness::TapDiff->compare($pl);
}

my $r = tap(<<'EOP');
use v5.42.0; use experimental 'class';
class WR {
    my sub _f($n) { return $n->{fields} // {} }
    my %W = (push => 1);
    my sub writes($name) { return $W{$name} ? 1 : 0 }
    method check( $name, $g ) {
        my @nodes = $g->{nodes}->@*;
        my %by = map { ( $_->{id} => $_ ) } @nodes;
        my $record   = sub ($n) { $n->{op} eq 'Assign' && _f($n)->{record} };
        my $targets  = sub ($n) { ( $n->{inputs} // [] )->@[ 0 .. ( _f($n)->{targets} // 1 ) - 1 ] };
        my $name_of = sub ($n) {
            return undef unless $n && $n->{op} =~ /\A(?:LexicalAccess|ArrayLiteral|HashLiteral)\z/;
            my $f = _f($n);
            return defined $f->{symbol} ? ( $f->{sigil} // '' ) . $f->{symbol} : undef;
        };
        my $container = sub ($n) { $by{ ( $n->{op} eq 'Slice' ? $n->{inputs}[-1] : $n->{inputs}[0] ) // '' } };
        my %mutated;
        for my $n ( grep { !$record->($_) } @nodes ) {
            my ( $op, $f, $in ) = ( $n->{op}, _f($n), $n->{inputs} // [] );
            my @written =
                  $op eq 'Assign' ? $targets->($n)
                : $op eq 'Call' ? ( ( $f->{dispatch_kind} // '' ) ne 'builtin' || writes( $f->{name} ) ? @$in : () )
                : $op =~ /\A(?:Ref|LocalAlias|Delete|ElemRestore|MakeCell|EntryWrite|CellWrite|Chomp)\z/ ? ( $in->[0] )
                : $op =~ /\A(?:AnonSub|RegexSubst|Transliterate)\z/ ? @$in
                :                                                   ();
            for my $t ( map { $by{$_} } grep { defined && !ref } @written ) {
                $t = $container->($t) while $t && $t->{op} =~ /\A(?:Subscript|Slice)\z/;
                my $k = $name_of->($t);
                $mutated{$k} = 1 if defined $k;
            }
        }
        return join ',', sort keys %mutated;
    }
}
my $g = { nodes => [
    { id => 1, op => 'LexicalAccess', fields => { sigil => '$', symbol => 'x' } },
    { id => 2, op => 'LexicalAccess', fields => { sigil => '@', symbol => 'a' } },
    { id => 3, op => 'Subscript', inputs => [2] },
    { id => 4, op => 'Assign', inputs => [1, 9] },
    { id => 5, op => 'Call', fields => { name => 'push', dispatch_kind => 'builtin' }, inputs => [3] },
    { id => 6, op => 'Call', fields => { name => 'length', dispatch_kind => 'builtin' }, inputs => [1] },
    { id => 7, op => 'Delete', inputs => [3] },
    { id => 8, op => 'Call', fields => { name => 'f', dispatch_kind => 'direct' }, inputs => [1] },
] };
say WR->new->check('t', $g);
EOP
is $r->{verdict}, 'SAME', 'a call in one arm, a deref waiting for the other' or diag $r->{why} // explain $r;

# (A foreach STORING THROUGH ITS ALIAS of a map's list: perl's map hands on
# copies: the hash is unchanged.)
$r = tap(q{use v5.36; sub g ($x) { $x + 1 } my %h = (a => 1, b => 2); for my $t ( map { $h{$_} } sort keys %h ) { $t = g($t) while $t < 5; print $t } print " $h{a} $h{b}\n";});
is $r->{verdict}, 'SAME', 'a foreach storing through a map\'s copies' or diag $r->{why} // explain $r;

# (and in a program with an eval: a copy is never read-only, the store never dies)
$r = tap(q{use v5.36; sub g ($x) { $x + 1 } my $e = eval { 1 }; my %h = (a => 1, b => 2); for my $t ( map { $h{$_} } sort keys %h ) { $t = g($t) while $t < 5; print $t } print " $h{a} $h{b} $e\n";});
is $r->{verdict}, 'SAME', 'a foreach storing through a map\'s copies, with an eval' or diag $r->{why} // explain $r;

done_testing;
