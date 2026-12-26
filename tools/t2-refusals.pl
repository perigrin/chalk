#!/usr/bin/perl
# ABOUTME: Every reason T2 has not to lower a program, from one load of it: each sub is lowered on its own,
# ABOUTME: and one that is refused does not stop the rest (lower_program stops at the first).
#
#   perl -Ilib -It/lib tools/t2-refusals.pl WIRE [SUB ...]     (B::SoN's wire: perl -MO=-q,SoN,sereal,not_package=SoN FILE > WIRE)
#
# With SUBs (full names), those and what they make or call, and not the main line.
#
# Prints `reason<TAB>sub` for each sub refused (its first reason only), then
# the reasons counted, most subs first. A sub a refused one makes or calls in
# a way that needs it (a closure, a callee refused before its body) is
# `blocked`; one no sub reached (a closure of a refused sub) is `not reached`.
use v5.42.0;
use Chalk::CodeGen::Pipeline;
use Chalk::Target::LLVM::Lower;

my $file = shift // die "usage: $0 WIRE [SUB ...]\n";
my %only = map { ( $_ => 1 ) } @ARGV;
my $wire = do { open my $h, '<:raw', $file or die "$file: $!\n"; local $/; <$h> };
STDOUT->autoflush(1);

my $B = 'Chalk::Target::LLVM::Builder';
my ( %why, %built, $loaded );
my $note = sub ( $name, $reason ) { say "$reason\t$name" unless $why{$name} && $name ne '(program)'; $why{$name} //= $reason };
my $reason = sub ($err) { $err =~ s/\n.*//sr =~ s/\AT2: out of its slices \((.*)\)\z/$1/r };

no strict 'refs';
no warnings 'redefine';
my ( $out, $func, $build, $passes ) = map { \&{"${B}::$_"} } qw(out func build _branch_choices);
# (lower_program's own checks, before it builds: each noted, none stops it)
*{"${B}::out"} = sub ($r) { $note->( '(program)', $r ); return };
# (its passes keep a refusal for whoever asks)
*{"${B}::_branch_choices"} = sub { local *{"${B}::out"} = $out; $passes->(@_) };
my $reached = \&Chalk::IR::ReferenceFlow::scalar_deref_reached;
*{'Chalk::IR::ReferenceFlow::scalar_deref_reached'} = sub {
    my $r = eval { scalar $reached->(@_) };
    $note->( '(program)', $reason->($@) ) if $@;
    return $r;
};
*{"${B}::func"} = sub ( $b, $sub, $name, %o ) {
    my $k = refaddr($sub);
    die "blocked by $name\n" if $why{$name} && !$b->{funcs}{$k};
    return $b->{funcs}{$k} if $b->{funcs}{$k};
    $built{$k} = 1;
    my $fn = eval { $func->( $b, $sub, $name, %o ) };
    return $fn if $fn;
    $note->( $name, $reason->($@) );
    return $b->{funcs}{$k} // die "blocked by $name\n";
};
*{"${B}::build"} = sub ( $t2, $ret ) {
    $loaded = 1;
    *{"${B}::out"} = $out;
    unless (%only) { eval { $build->( $t2, $ret ); 1 } or $note->( '(main line)', $reason->($@) ) }
    my @subs = map { my $c = $_; map { [ $_, $c->name . '::' . $_->name ] } grep { $_->graph } $c->subs, $c->methods } $t2->{mop}->classes;
    for my $s ( grep { $_->[1] !~ /__ANON__/ && ( !%only || $only{ $_->[1] } ) } @subs ) { eval { $t2->func(@$s) } }
    my @missed = grep { !$built{ refaddr( $_->[0] ) } } @subs;
    say 'not reached: ' . @missed;
    say 'subs: ' . @subs . ', refused: ' . ( keys %why );
    my %n; $n{ $_ =~ s/\Ablocked by .*/blocked/r }++ for values %why;
    say sprintf '%5d  %s', $n{$_}, $_ for sort { $n{$b} <=> $n{$a} || $a cmp $b } keys %n;
    die "surveyed\n";
};
my ( $units, undef, undef, $err ) = Chalk::CodeGen::Pipeline->new->run_detail( $wire, sub ( $g, $m ) {
    my $p = $g->{'main::__PROGRAM__'} or return ();
    my $r = $p->returns->[0] or return ();
    return [ 'main::__PROGRAM__', $r ];
}, program_mode => 1 );
die 'nothing lowered: ' . ( $err // ( $units->[0] // {} )->{err} // $Chalk::Target::LLVM::Lower::PATH->{why} // 'no reason given' ) . "\n" unless $loaded;
