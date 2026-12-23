#!/usr/bin/perl
# ABOUTME: Builds chalk's runtime part for containers' metaclasses (Chalk::Impl::*, a stash's Chalk::MOP::Class):
# ABOUTME: each compiled once (B::SoN -> T2 library mode) into Impl.ll, with Impl.tsv naming its functions.
#
#   PERL5_SON_LIB=... perl -Ilib tools/build-impl-runtime.pl [OUTDIR]
#
# OUTDIR defaults to lib/Chalk/Target/LLVM/Runtime, where the result is
# committed (t/bootstrap/impl-runtime-is-built-and-current.t fails when it is
# stale). Impl.tsv: one line per function, `class<TAB>sub<TAB>function`; a
# class T2 refuses is one line, `class<TAB>-<TAB>REFUSED: why` -- a program
# whose container needs it is then refused by that reason, never run without it.
use v5.42.0;
use lib 'lib';
use Chalk::Sereal::Decoder;
use Chalk::IR::Serialize::JSON;
use Chalk::Target::LLVM::Lower;

my $SON = $ENV{PERL5_SON_LIB} // die "set PERL5_SON_LIB to B::SoN's lib\n";
my $out = shift // 'lib/Chalk/Target/LLVM/Runtime';

# WHAT THE RUNTIME CALLS on a metaobject: its constructor, the container
# protocol, a class's own start-up and registry entry points -- and what
# those reach in their class.
my @PROTOCOL = qw(new FETCH STORE EXISTS DELETE CLEAR FIRSTKEY NEXTKEY);
my %ROOTS = ( 'Chalk::Impl::INC' => ['enter'], 'Chalk::MOP::Class' => ['declare_symbols'] );

my @classes = ( ( map { s{\Alib/}{}r =~ s{\.pm\z}{}r =~ s{/}{::}gr } sort glob 'lib/Chalk/Impl/*.pm' ), 'Chalk::MOP::Class' );
my ( @ll, @tsv );
for my $class (@classes) {
    ( my $file = "lib/$class.pm" ) =~ s{::}{/}g;
    my $bytes = qx($^X -I$SON -Ilib -MO=-q,SoN,sereal,package=$class $file 2>/dev/null);
    die "$class: B::SoN gave no wire for $file\n" unless $? == 0 && length $bytes;
    my $graphs = Chalk::IR::Serialize::JSON->from_json( Chalk::Sereal::Decoder->new->decode($bytes) );
    my $mop = ( map { $graphs->{$_}->mop } sort keys %$graphs )[0];
    my $ll = Chalk::Target::LLVM::Lower->lower_library( mop => $mop, class => $class, roots => [ @PROTOCOL, ( $ROOTS{$class} // [] )->@* ] );
    unless ( defined $ll ) {
        push @tsv, join( "\t", $class, '-', "REFUSED: $Chalk::Target::LLVM::Lower::PATH->{why}" );
        next;
    }
    push @ll, $ll;
    push @tsv, map { join( "\t", $class, $_->[0], $_->[1] ) } $Chalk::Target::LLVM::Lower::PATH->{functions}->@*;
}
for ( [ 'Impl.ll', join( "\n\n", @ll ) . "\n" ], [ 'Impl.tsv', join( "\n", @tsv ) . "\n" ] ) {
    my ( $name, $text ) = @$_;
    open my $fh, '>:raw', "$out/$name" or die "$out/$name: $!\n";
    print $fh $text;
    close $fh or die "$out/$name: $!\n";
}
say "wrote $out/Impl.ll and $out/Impl.tsv (", scalar(@classes), ' classes)';
