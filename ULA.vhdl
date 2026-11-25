library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

-- OPERACOES:
-- ADD 3P
-- ADD CTE
-- SUB CTE
-- SUB 2P
-- CARGA CTE

entity ULA is
    port(
        prim_valor    : in  signed(31 downto 0);
        seg_valor     : in  signed(31 downto 0);
        seletor_1     : in  std_logic; --SELETORES que definem a operacao da ULA
        seletor_2     : in  std_logic;
        resultado     : out signed(31 downto 0);
        OV            : out std_logic; --OVERFLOW
        Z             : out std_logic; --ZERO
        N             : out std_logic;  --NEGATIVO
        resultado_RAM : out unsigned(6 downto 0); -- saida de dados da ULA para a RAM
        seletor_RAM   : in std_logic -- seletor que define se a ULA vai enviar o resultado para a RAM
    );
end entity ULA;

architecture a_ULA of ULA is

  signal resultado_soma : signed(32 downto 0);
  signal resultado_sub  : signed(32 downto 0);
  signal resultado_int  : signed(31 downto 0);
    
begin
    resultado_soma <= ('0' & prim_valor) + ('0' & seg_valor);
    resultado_sub  <= ('0' & prim_valor) - ('0' & seg_valor);

    resultado_int <= resultado_soma(31 downto 0) when seletor_1 = '0' and seletor_2 = '0' else
                     resultado_sub(31 downto 0)  when seletor_1 = '0' and seletor_2 = '1' else
                     seg_valor                   when seletor_1 = '1' and seletor_2 = '0' else --carregar cte
                     (others => '0');

    resultado <= resultado_int;

    OV <= '1' when (prim_valor > 0 and seg_valor > 0 and prim_valor + seg_valor < 0 ) or
                   (prim_valor < 0 and seg_valor < 0 and prim_valor + seg_valor > 0 ) else
                   '0';
                  
    Z <= '1' when (prim_valor - seg_valor = 0) else '0';
    
    N <= resultado_int(31);

    resultado_RAM <= unsigned(resultado_int(6 downto 0)) when seletor_RAM = '1' else (others => '0');
    
end architecture;