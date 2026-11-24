library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ROM is
   port( 
       address_ROM  : in  unsigned(6 downto 0);
       instruction  : out unsigned(15 downto 0);
       read_en      : in  std_logic
   );
end entity;

architecture a_ROM of ROM is
   type mem is array (0 to 127) of unsigned(15 downto 0);
   constant content_rom : mem := (
      -- caso address_ROM => conteudo
      0  => B"0001_000_000000010", -- LD R0,2
      1  => B"0001_001_000000010", -- LD R1,2
      2  => B"1011_000_001_000000", -- SW R0, 0(R1)
      3  => B"0011_000_000_000001", -- ADDI R0,R0,1
      4  => B"0011_001_001_000001", -- ADDI R1,R1,1
      5  => B"0100_010_001_100000", -- SUBI R2,R1,32
      6  => B"1001_000000000010", -- BPL R2,32,2
      -- 0 ao 6 preencheendo a RAM com valores 2 a 32

      --7  => B"0001_000_000000000", -- LD R0,0

      --8  => B"0001_001_000000010", -- LD R1,2
      --9  => B"1011_000_001_000000", -- SW R0, 0(R1)
      --10 => B"0011_001_001_000010", -- ADDI R1,R1,2
      --11 => B"0100_010_001_100000", -- SUBI R2,R1,32
      --12 => B"1001_000000001001", -- BPL R2,32,9
      -- eliminando os multiplos de 2 da RAM
      
      --13  => B"0001_001_000000011", -- LD R1,3
      --14 => B"1011_000_001_000000", -- SW R0, 0(R1)
      --15 => B"0011_001_001_000011", -- ADDI R1,R1,3
      --16 => B"0100_010_001_100000", -- SUBI R2,R1,32
      --17 => B"1001_000000001110", -- BPL R2,32,14
      -- eliminando os multiplos de 3 da RAM 
      
      --18  => B"0001_001_000000101", -- LD R1,5
      --19 => B"1011_000_001_000000", -- SW R0, 0(R1)
      --20 => B"0011_001_001_000101", -- ADDI R1,R1,5
      --21 => B"0100_010_001_100000", -- SUBI R2,R1,32
      --22 => B"1001_000000010011", -- BPL R2,32,19
      -- eliminando os multiplos de 5 da RAM 

      --23  => B"0001_001_000000111", -- LD R1,7
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 7 da RAM 

      --23  => B"0001_001_000001011", -- LD R1,11
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 11 da RAM 

      --23  => B"0001_001_000001101", -- LD R1,13
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 13 da RAM 

      --23  => B"0001_001_000010001", -- LD R1,17
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 17 da RAM 

      --23  => B"0001_001_000010011", -- LD R1,19
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 19 da RAM 
   
      --23  => B"0001_001_000010111", -- LD R1,23
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 23 da RAM 

      --23  => B"0001_001_000011101", -- LD R1,29
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 29 da RAM 

      --23  => B"0001_001_000011111", -- LD R1,31
      --24 => B"1011_000_001_000000", -- SW R0, 0(R1)
      -- eliminando o numero 31 da RAM 



      others => (others=>'0')
   );
begin
      instruction <= content_rom(to_integer(address_ROM)) when read_en = '1' else
                     (others => '0');

end architecture;