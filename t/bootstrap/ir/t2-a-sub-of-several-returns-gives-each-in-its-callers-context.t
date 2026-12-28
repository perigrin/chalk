# ABOUTME: A sub with several returns gives each one's list in list context and that return's own scalar
# ABOUTME: in scalar context -- also where one of them is `$c ? ($x) : ()`, or a list whose last item is a list.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;
use Chalk::CodeGen::Harness::LLI;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
Chalk::CodeGen::Harness::LLI->lli;
use Chalk::CodeGen::Harness::TapDiff ();

my %case = (
    # FOUND SELF-HOSTING: T2's own call_targets. The first call gave 1, the second 1, for perl's 2 and 7.
    'a choice of one value or none, beside an array' => <<'P',
sub f ($k, $h) { if ($k) { return $h->{x} ? ( $h->{x} ) : () } my @t = ( $h->{y} // [] )->@*; return @t }
for my $a ( [ 0, { y => [ 4, 5 ] } ], [ 0, {} ], [ 1, { x => 7 } ], [ 1, {} ] ) {
    my @l = f(@$a); my $n = f(@$a);
    print "[@l] ", $n // 'undef', "\n";
}
P
    'the same, a third way giving nothing' => <<'P',
sub f ($k, $h) {
    if ( $k eq 'd' ) { my $t = $h->{x}; return defined($t) && $t ? ($t) : () }
    return () unless $k eq 'm';
    my @t = ( $h->{y} // [] )->@*;
    return () if !@t;
    return @t;
}
for my $a ( [ 'd', { x => 3 } ], [ 'd', {} ], [ 'q', {} ], [ 'm', {} ], [ 'm', { y => [ 4, 5, 6 ] } ] ) {
    my @l = f(@$a); my $n = f(@$a);
    print "[@l] ", $n // 'undef', "\n";
}
P
    # (perl's sort gives undef in scalar context)
    'a sort' => <<'P',
sub f ($h) { return sort keys $h->%* }
my @l = f( { b => 1, a => 2 } ); my $n = f( { b => 1, a => 2 } );
print "[@l] ", defined $n ? 'defined' : 'undef', "\n";
P
    'a sort or nothing' => <<'P',
sub f ($h) { return defined $h ? sort keys $h->%* : () }
my @l = f( { b => 1, a => 2 } ); my @m = f(undef); my $n = f( { b => 1 } );
print "[@l] [@m] ", defined $n ? 'defined' : 'undef', "\n";
P
);
for my $name ( sort keys %case ) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42;\n", $case{$name};
    close $fh;
    my $r = Chalk::CodeGen::Harness::TapDiff->compare($pl);
    is $r->{verdict}, 'SAME', $name or diag $r->{why} // explain $r;
}

done_testing;
