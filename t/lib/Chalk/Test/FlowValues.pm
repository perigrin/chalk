# ABOUTME: Which types a value perl has is in; and, as -MChalk::Test::FlowValues=probe, the main::PROBE
# ABOUTME: of a program of t/corpus/flow, which reports each value it is given to the file FLOW_REPORT.
package Chalk::Test::FlowValues;
use v5.42.0;
use builtin qw(is_bool);
no warnings 'experimental::builtin';

# (a conversion perl warns about loses something: the value is not of the type)
sub _quietly ($code) {
    my $lost;
    local $SIG{__WARN__} = sub ($) { $lost = 1 };
    use warnings;
    my $r = eval { $code->() };
    return $lost || $@ ne '' ? undef : $r;
}
sub _finite ($v) { return $v == $v && $v - $v == 0 }

# A value is in a type of numbers or text if converting it changes nothing.
my %HOLDS = (
    Scalar    => sub ($) { 1 },
    Undef     => sub ($v) { !defined $v },
    True      => sub ($v) { defined $v && !ref $v && "$v" eq '1' },
    False     => sub ($v) { is_bool($v) && !$v },
    Str       => sub ($v) { defined $v && !ref $v && ref \$v ne 'GLOB' && !( is_bool($v) && !$v ) },
    Num       => sub ($v) { my $n = _number($v); defined $n && _finite($n) },
    Int       => sub ($v) { my $n = _number($v); defined $n && _finite($n) && int( 0 + sprintf '%.15g', $n ) == 0 + sprintf '%.15g', $n },
    Inf       => sub ($v) { my $n = _number($v); defined $n && $n == $n && !_finite($n) },
    NaN       => sub ($v) { my $n = _number($v); defined $n && $n != $n },
    Glob      => sub ($v) { ref \$v eq 'GLOB' },
    Ref       => sub ($v) { ref $v ne '' },
    'Blessed[Ref]' => sub ($v) { defined blessed($v) },
);
my %REFERENT = ( ArrayRef => 'ARRAY', HashRef => 'HASH', CodeRef => 'CODE', ScalarRef => 'SCALAR|REF|LVALUE|VSTRING', GlobRef => 'GLOB' );
for my $t ( keys %REFERENT ) {
    my $is = qr/\A(?:$REFERENT{$t})\z/;
    $HOLDS{$t} = sub ($v) { ref $v ne '' && reftype($v) =~ $is };
    $HOLDS{ 'Blessed[Ref[' . $t =~ s/Ref\z//r . ']]' } = sub ($v) { defined blessed($v) && reftype($v) =~ $is };
}

# _number($v) -> the number $v is written as, or undef: '3.0' is text that converts to one.
sub _number ($v) {
    return undef if !defined $v || ref $v || ref \$v eq 'GLOB' || is_bool($v) && !$v;
    my $n = _quietly( sub () { 0 + $v } ) // return undef;
    return "$n" eq "$v" || sprintf( '%.15g', $n ) eq "$v" ? $n : undef;
}

# _cut($sep, $text) -> its parts, cut where $sep is in no brackets.
sub _cut ( $sep, $text ) {
    my ( $deep, @part ) = ( 0, '' );
    for my $c ( split //, $text ) {
        $deep += $c eq '[' ? 1 : $c eq ']' ? -1 : 0;
        if ( $c eq $sep && !$deep ) { push @part, '' }
        else                        { $part[-1] .= $c }
    }
    return map { s/\A\s+|\s+\z//gr } @part;
}

# holds($type, @v) -> true where @v is in it: one value, or a list's.
sub holds ( $type, @v ) {
    my @any = _cut( '|', $type );
    return scalar grep { holds( $_, @v ) } @any if @any > 1;
    return 0 if $type eq 'None';
    if ( $type =~ /\AList\[(.*)\]\z/ ) {
        my @want  = _cut( ',', $1 );
        my $rest  = $want[-1] =~ /\.\.\.\z/ ? pop(@want) =~ s/\.\.\.\z//r : undef;
        my $least = grep { !/\?\z/ } @want;
        return 0 if @v < $least || @v > @want && !defined $rest;
        return !grep { !holds( ( $want[$_] // $rest ) =~ s/\?\z//r, $v[$_] ) } 0 .. $#v;
    }
    my $in = $HOLDS{$type} // die "no type $type\n";
    return @v == 1 && $in->( $v[0] );
}

sub import ( $, $as = '' ) {
    return unless $as eq 'probe';
    my @type = split /\n/, $ENV{FLOW_TYPES};
    open my $to, '>', $ENV{FLOW_REPORT} or die "$ENV{FLOW_REPORT}: $!\n";
    $to->autoflush;
    no warnings 'once';
    *main::PROBE = sub ( $n, @v ) {
        my $what = join ', ', map { !defined ? 'undef' : ref $_ ? reftype($_) : "'" . ( $_ =~ s/\s+/ /gr ) . "'" } @v;
        print $to join( "\t", $n, holds( $type[$n], @v ) ? 1 : 0, "($what)" ), "\n";
        return;
    };
    return;
}

1;
