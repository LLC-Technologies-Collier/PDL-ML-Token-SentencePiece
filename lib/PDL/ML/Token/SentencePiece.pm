package PDL::ML::Token::SentencePiece;

use 5.010;
use strict;
use warnings;
use Carp qw(croak);
use XSLoader;
use PDL::Core ();
use PDL::Lite ();

our $VERSION = '0.016';

XSLoader::load('PDL::ML::Token::SentencePiece', $VERSION);

sub new {
    my ($class, %args) = @_;
    my $self = $class->_new();
    if (defined $args{model}) {
        $self->load($args{model});
    }
    return $self;
}

sub load {
    my ($self, $file) = @_;
    croak 'Model filename required' unless defined $file;
    if (!ref($self)) {
        return $self->new(model => $file);
    }
    $self->_load($file) or croak "Failed to load SentencePiece model '$file'";
    return $self;
}

sub encode {
    my ($self, $text, $type) = @_;
    $type = PDL::indx() unless defined $type;
    my $ids = $self->_encode_as_ids($text // '');
    return PDL::Core::pdl($type, $ids);
}

sub vocab_size {
    my ($self) = @_;
    return $self->piece_size();
}

sub decode {
    my ($self, $ids_pdl) = @_;
    my @ids = ref($ids_pdl) && eval { $ids_pdl->isa('PDL') }
        ? $ids_pdl->list
        : (ref($ids_pdl) eq 'ARRAY' ? @{$ids_pdl} : ());
    return $self->_decode_ids(\@ids);
}

sub CLONE_SKIP { 1 }

1;

__END__

=head1 NAME

PDL::ML::Token::SentencePiece - SentencePiece C++17/XS tokenizer bindings for PDL ndarrays

=head1 SYNOPSIS

    use PDL::ML::Token::SentencePiece;

    my $sp  = PDL::ML::Token::SentencePiece->new(model => 'tokenizer.model');
    my $ids = $sp->encode('Hello, world!');  # PDL indx ndarray
    my $txt = $sp->decode($ids);

=head1 DESCRIPTION

C<PDL::ML::Token::SentencePiece> provides C++17/XS bindings to Google's
C<libsentencepiece> library, encoding text directly into L<PDL> C<indx>
token-ID ndarrays and decoding token ndarrays back to text.

=head1 TUTORIAL

This tutorial shows how to load a trained SentencePiece C<.model> file, inspect
its vocabulary size, encode text into a 1-D C<indx> L<PDL> token-ID ndarray,
and decode token IDs back into text.

    use strict;
    use warnings;
    use PDL;
    use PDL::ML::Token::SentencePiece;

    # 1. Load a SentencePiece model (e.g. from Llama, Gemma, or T5)
    my $model_path = $ARGV[0] // 'tokenizer.model';
    my $sp = PDL::ML::Token::SentencePiece->new(model => $model_path);

    printf "Loaded SentencePiece vocabulary (%d pieces)\n", $sp->piece_size;

    # 2. Encode text into a 1-D PDL indx ndarray of token IDs
    my $text = 'PDL brings fast n-dimensional arrays to Perl.';
    my $ids  = $sp->encode($text);
    print "Token IDs ($ids->nelem tokens): $ids\n";

    # 3. Decode the PDL ndarray (or an arrayref of IDs) back to text
    my $decoded = $sp->decode($ids);
    print "Decoded: $decoded\n";

See C<examples/quickstart.pl> in the distribution for a runnable version of this
tutorial.

=head1 METHODS

=head2 new

=for ref

Create a tokenizer, and load a model if one is given.

=for usage

    my $sp = PDL::ML::Token::SentencePiece->new(model => $file);
    my $sp = PDL::ML::Token::SentencePiece->new;

Without C<model>, call L</load> before using the tokenizer. Dies if the model
cannot be loaded.

=head2 load

=for ref

Load a SentencePiece model file.

=for usage

    my $sp = PDL::ML::Token::SentencePiece->load($file);
    $sp->load($file);

Called on the class, it creates a new tokenizer. Returns the tokenizer. Dies if
the file cannot be loaded.

=head2 encode

=for ref

Encode text into an ndarray of token IDs.

=for usage

    my $ids = $sp->encode($text);
    my $ids = $sp->encode($text, long);

Returns a 1-D ndarray. The second argument is its L<PDL::Type>, C<indx> by
default. An undefined C<$text> counts as empty. Text after a NUL character is
ignored. The library gets the string's internal bytes, so call
C<utf8::upgrade($text)> first if it can hold Latin-1 characters that Perl does
not store as UTF-8. Dies if the library reports an error.

=head2 decode

=for ref

Decode token IDs back into text.

=for usage

    my $text = $sp->decode($ids);
    my $text = $sp->decode([ 5, 12, 7 ]);

Takes an ndarray, which is flattened, or an arrayref. Any other argument counts
as an empty list. Returns a character string. Dies if the library reports an
error.

=head2 piece_size

=for ref

Return the number of pieces in the model's vocabulary.

=for usage

    my $n = $sp->piece_size;

=head2 vocab_size

=for ref

Return the vocabulary size. The same as C<piece_size>.

=for usage

    my $n = $sp->vocab_size;

=head1 TYPES

Returns 1-D token-ID ndarrays of type C<indx>, or of the type passed to
L</encode>. SentencePiece's own IDs are C<int>, so they also fit in C<long>.

=head1 AUTHOR

C.J. Collier E<lt>cjac@google.comE<gt>

=head1 COPYRIGHT AND LICENSE

Copyright 2026 Google LLC

This library is free software; you can redistribute it and/or modify it under
the same terms as Perl itself.

=cut
