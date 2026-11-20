library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity MUX_RAM_ULA is
    port(
        seletor_banco : in  std_logic;
        data_RAM      : in  signed(31 downto 0);
        data_ULA      : in  signed(31 downto 0);
        data_out      : out signed(31 downto 0)
    );
end entity;

architecture rtl of MUX_RAM_ULA is

begin

    data_out <= data_RAM when seletor_banco = '1' else data_ULA;

end architecture;