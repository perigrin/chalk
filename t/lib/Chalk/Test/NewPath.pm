# ABOUTME: Runs a small Perl program through B::SoN and the LLVM builder that is being written beside
# ABOUTME: the one in use (Order, Repr, Lowering, Assembler), and through perl, for its tests.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::CodeGen::Harness::LLI;
use Chalk::CodeGen::Pipeline ();
use Chalk::Target::LLVM::Assembler;
use Chalk::Test::Temp;

class Chalk::Test::NewPath {
    field $son :param :reader = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";

    # graph($source) -> ( the program's Return, its MOP ), as T1 leaves them. The selector names no
    # unit, so the builder in use never sees the graph and leaves nothing on its nodes.
    method graph ($source) {
        my ( $fh, $file ) = Chalk::Test::Temp->file('.pl');
        print $fh $source;
        close $fh;
        my $wire = qx($^X -I$son -MO=-q,SoN,sereal $file 2>/dev/null);
        my ( $ret, $mop );
        my $keep = sub ( $graphs, $its_mop ) {
            my $program = $graphs->{'main::__PROGRAM__'} or return ();
            ( $ret, $mop ) = ( $program->returns->[0], $its_mop );
            return ();
        };
        my ( undef, undef, undef, $err ) = Chalk::CodeGen::Pipeline->new->run_detail( $wire, $keep, program_mode => 1 );
        die "load: $err\n"                  if $err;
        die "no graph of the program\n" unless $ret;
        return ( $ret, $mop );
    }

    # text($source) -> its LLVM module, by the new builder.
    method text ($source) {
        my ($ret) = $self->graph($source);
        return Chalk::Target::LLVM::Assembler->new( ret => $ret )->text;
    }

    # run($source), perl($source) -> { out, err, exit }: the compiled program's, and perl's own.
    method run  ($source) { return $self->_ran( Chalk::CodeGen::Harness::LLI->lli, '.ll', $self->text($source) ) }
    method perl ($source) { return $self->_ran( $^X, '.pl', $source ) }

    method _ran ( $command, $suffix, $text ) {
        my ( $fh, $file ) = Chalk::Test::Temp->file($suffix);
        print $fh $text;
        close $fh;
        my ( $err_fh, $err_file ) = Chalk::Test::Temp->file('.err');
        my $out  = qx($command $file 2>$err_file);
        my $exit = $? >> 8;
        return { out => $out, err => join( '', <$err_fh> ), exit => $exit };
    }
}

1;
