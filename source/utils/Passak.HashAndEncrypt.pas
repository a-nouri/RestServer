unit Passak.HashAndEncrypt;

interface

uses
  System.SysUtils,
  System.Classes,
  Dialogs,
  System.NetEncoding,
  //DCPmd5,
  DCPrc6,
  DCPsha512,
  mormot.core.unicode,
  mormot.crypt.core,
  mormot.core.base,
  mormot.crypt.secure,
  mormot.core.text,
  mormot.db.sql,

  utils.common.functions;

type
  THashAndCrypt = class
  public
    class function HashMD5(AStr: string): string;
    class function HashMD5_file(const FileName: string): RawUtf8;
    class function HashMD5_stream(source: tstream): RawUtf8;
    class function Rc6Decrypt(ciphertext, keystr: string): string;
    class function Rc6Encrypt(plaintext, keystr: string): string;
    class function AESEncrypt(PlainText: string; AKey: RawByteString): string;
    class function AESDecrypt(CipherText: string; AKey: RawByteString): string;
    class function HexToString(msg: string): string;
  end;

implementation

(*function HashMD5_file(file_name: string): string;
var
  Hash: TDCP_md5;
  i: Integer;
  Digest: array of Byte;
  source: TFileStream;
begin
  source := nil;
  try
    source := TFileStream.Create(file_name, fmOpenRead);
    // open the file specified by Edit1
  except
    MessageDlg('Unable to open file', mtError, [mbOK], 0);
  end;
  if source <> nil then
  begin
    Hash := TDCP_md5.Create(nil);
    SetLength(Digest, Hash.HashSize div 8);
    Hash.Init;
    Hash.UpdateStream(source, source.Size);
    Hash.Final(Digest[0]);
    FreeAndNil(Hash);
    FreeAndNil(source);
    result := '';
    for i := 0 to length(Digest) - 1 do
      result := result + IntToHex(Digest[i], 2);
  end;
end;
*)

class function THashAndCrypt.HashMD5_file(const FileName: string): RawUtf8;
var
  FileStream: TFileStream;
begin
  FileStream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
  try
    Result := HashMD5_stream(FileStream); // Using the function from previous answer
  finally
    FileStream.Free;
  end;
end;

(*function HashMD5_stream(source: tstream): string;
var
  Hash: TDCP_md5;
  i: Integer;
  Digest: array of Byte;
begin
  if source <> nil then
  begin
    Hash := TDCP_md5.Create(nil);
    SetLength(Digest, Hash.HashSize div 8);
    Hash.Init;
    Hash.UpdateStream(source, source.Size);
    Hash.Final(Digest[0]);
    FreeAndNil(Hash);
    result := '';
    for i := 0 to length(Digest) - 1 do
      result := result + IntToHex(Digest[i], 2);
  end;
end;
*)

class function THashAndCrypt.HashMD5_stream(source: TStream): RawUtf8;
var
  Data: RawByteString;
  Size: Int64;
begin
  Size := source.Size - source.Position;
  SetLength(Data, Size);
  source.ReadBuffer(Pointer(Data)^, Size);
  Result := Md5(Data);
end;

class function THashAndCrypt.Rc6Decrypt(ciphertext, keystr: string): string;
var
  Cipher: TDCP_rc6;
begin
  Cipher := TDCP_rc6.Create(nil);
  Cipher.InitStr(keystr, TDCP_sha512);
  result := Cipher.DecryptString(ciphertext);
  Cipher.Burn;
  FreeAndNil(Cipher);
end;

class function THashAndCrypt.Rc6Encrypt(plaintext, keystr: string): string;
var
  Cipher: TDCP_rc6;
begin
  Cipher := TDCP_rc6.Create(nil);
  Cipher.InitStr(keystr, TDCP_sha512);
  result := Cipher.EncryptString(plaintext);
  Cipher.Burn;
  FreeAndNil(Cipher);
end;

class function THashAndCrypt.HashMD5(AStr: string): string;
var
  rawStr: RawByteString;
begin
  rawStr := StringToUtf8(AStr);
  Result := Md5(rawStr);
end;

class function THashAndCrypt.AESEncrypt(PlainText: string; AKey: RawByteString): string;
var
  Lkey : RawByteString;
  CryptCipher: ICryptCipher;
  dest: TBytes;
  Bytes: TBytes;
begin
  Lkey := mormot.core.text.HexToBin(SHA256(AKey));
  Bytes := TEncoding.UTF8.GetBytes(PlainText);

  CryptCipher := mormot.crypt.secure.Encrypt('aes-256-gcm', Pointer(Lkey));

  CryptCipher.Process(Bytes, dest, nil);

  Result := TNetEncoding.Base64.EncodeBytesToString(dest);
end;

class function THashAndCrypt.AESDecrypt(CipherText: string; AKey: RawByteString): string;
var
  Lkey : RawByteString;
  CryptCipher: ICryptCipher;
  dest: TBytes;
  Bytes: TBytes;
begin
  Lkey := mormot.core.text.HexToBin(SHA256(AKey));

  Bytes := TNetEncoding.Base64.DecodeStringToBytes(CipherText);

  CryptCipher := mormot.crypt.secure.Decrypt('aes-256-gcm', Pointer(Lkey));

  CryptCipher.Process(Bytes, dest, nil);
  Result := TEncoding.UTF8.GetString(dest);
end;

class function THashAndCrypt.HexToString(msg: string): string;
var
  tmp: AnsiString;
begin
  Assert(not Odd(length(msg)), 'طول رشته در مبنای 16 باید زوج باشد');
  SetLength(tmp, length(msg) div 2);
  HexToBin(PWideChar(msg), @tmp[1], length(tmp));
  result := tmp;
end;

end.
