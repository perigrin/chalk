# ABOUTME: T2 takes no count for a number, nor for what it reads from memory and uses before anything could end it
# ABOUTME: (borrowing): the counts are gone from the text it prints, and the programs answer as perl's do.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::Temp;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";
use Chalk::CodeGen::Harness::LLI;
my $LLI = Chalk::CodeGen::Harness::LLI->lli;
require Chalk::CodeGen::Harness::TapDiff;

sub program ($src) {
    my ( $fh, $pl ) = Chalk::Test::Temp->file('.pl');
    print $fh "use v5.42; use feature 'class'; no warnings;\n$src\n";
    close $fh;
    return $pl;
}

# text($src, $sub) -> what T2 prints for a sub of the program
sub text ( $src, $sub ) {
    open my $in, '<', Chalk::CodeGen::Harness::TapDiff->ll_of( program($src) ) or die $!;
    my ( $on, $text ) = ( 0, '' );
    while ( my $l = <$in> ) {
        $on = 1 if $l =~ /^define internal .*\@f_main_$sub\(/;
        $text .= $l if $on;
        $on = 0 if $l eq "}\n";
    }
    return $text;
}

# no_count($src, $sub, $made, $name): the value the runtime's $made makes in $sub has no count of its own
sub no_count ( $src, $sub, $made, $name ) {
    my $text = text( $src, $sub );
    my ($v) = $text =~ /^  (%v\d+) = (?:call|load) .*\Q$made\E/m;
    ok( $v, "$name: made" ) or return diag $text;
    my @counts = $text =~ /^(  call void \@t2_(?:dup|drop)(?:_\w+)?\([^)]*\Q$v\E\))$/mg;
    is( "@counts", '', "$name: no count" );
}

sub same ( $name, $src ) {
    my $r = Chalk::CodeGen::Harness::TapDiff->compare( program($src) );
    is( $r->{verdict}, 'SAME', $name ) or diag "$r->{why}\nT2: $r->{llvm}{out}$r->{llvm}{err}\nperl: $r->{perl}{out}$r->{perl}{err}";
}

no_count( 'sub f ($h) { return length($h->{k}) + 1 } print f({ k => "abc" });', 'f', '@t2_hget(', 'an element whose length is asked' );
no_count( 'sub f ($r) { my @l = (1); push @l, $r->{l}->@*; return "@l" } print f({ l => [2, 3] });', 'f', '@t2_hget(', 'an array element read through' );
no_count( 'sub g ($h) { return $h->{k} } sub f ($h) { return g($h->{in}) . "x" } print f({ in => { k => 5 } });', 'f', '@t2_hget(', 'an argument of a quiet call' );
{
    my $src = 'sub f ($s) { my @w; for my $i (0 .. 3) { my $at = -1; while (@w) { $at = pop @w } push @w, $i, $s; print $at } return } f("a");';
    my $text = text( $src, 'f' );
    my @numbers = $text =~ /^  (%v\d+) = call %Slot \@t2_box_i64\(/mg;
    ok( scalar @numbers, 'numbers made' );
    is( scalar( grep { $text =~ /call void \@t2_dup\(%Slot $_\)/ } @numbers ), 0, 'a number merged with what may have a count: takes none' );
}

# WHERE SOMETHING MAY END IT, IT IS STILL HELD.
my $S = 'my $p = "ab"; sub mk ($n) { return $p . $n } ';   # (strings made at run time, so freed)
same 'emptied by the call'      => $S . 'sub g ($s, $h) { %$h = (); my @n = map { mk($_) } 1 .. 9; return $s } my %h = (k => mk(1)); print g($h{k}, \%h), "\n";';
same 'overwritten in between'   => $S . 'my %h = (k => mk(1)); my $r = \%h; my $v = $r->{k}; $r->{k} = mk(2); my @n = map { mk($_) } 3 .. 9; print $v, $r->{k}, "\n";';
same 'its owner gone first'     => $S . 'sub in { return { l => [ mk(1), mk(2) ] } } my @l; push @l, in()->{l}->@*; my @n = map { mk($_) } 3 .. 9; print "@l\n";';
same 'its owner gone, twice'    => $S . 'sub in { return { a => { b => { c => mk(1) } } } } print length( in()->{a}{b}{c} ), in()->{a}{b}{c}, "\n";';
same 'shifted and used'         => $S . 'my @a = (mk(1), mk(2)); my $x = $a[0]; my $y = shift @a; @a = (); my @n = map { mk($_) } 3 .. 9; print $x, $y, "\n";';
same 'one name, two methods'    => $S . 'class P { field $h :param; method v ($k) { return $h->{$k} } } class Q { field $h :param; method v ($k) { delete $h->{$k}; my @n = map { "z$_" } 1 .. 9; return 1 } } my %h = (k => mk(1)); sub g ($o, $s) { my $n = $o->v("k"); return $s . $n } sub f ($o, $h) { return g($o, $h->{k}) } print f(P->new(h => \%h), \%h), f(Q->new(h => \%h), \%h), "\n";';
same 'a store through @_'       => $S . 'sub g { $_[0] = mk(7); my @n = map { mk($_) } 1 .. 9; return $_[1] } my %h = (k => mk(1)); print g($h{k}, $h{k}), $h{k}, "\n";';
same 'a tie runs code'          => $S . 'our %g = (k => mk(1)); package T { sub TIEHASH ($c) { return bless {}, $c } sub FETCH ($s, $k) { %main::g = (); my @n = map { "z$_" } 1 .. 9; return 3 } } tie my %t, "T"; sub f ($r) { my $v = $r->{k}; my $n = $t{x}; return "$v$n" } print f(\%g), "\n";';
same 'an operator runs code'    => $S . 'our %g = (k => mk(1)); package O { use overload "+" => "plus"; sub plus ($a, $b, $s) { %main::g = (); my @n = map { "z$_" } 1 .. 9; return 3 } } my $o = bless {}, "O"; sub f ($r) { my $v = $r->{k}; my $n = $o + 1; return "$v$n" } print f(\%g), "\n";';
same 'pushed onto itself'       => $S . 'my %h = (l => [ mk(1), mk(2) ]); push $h{l}->@*, $h{l}->@*; print "$h{l}->@*\n";';
done_testing;
