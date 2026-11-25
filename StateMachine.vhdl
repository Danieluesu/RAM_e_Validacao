library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity StateMachine is
   port(  
       clk_SM: in  std_logic;
       rst_SM: in  std_logic;
       state:  out unsigned(1 downto 0)
   );
end entity;

architecture a_StateMachine of StateMachine is
   
   signal state_tmp: unsigned(1 downto 0);

begin
   process(clk_SM,rst_SM)
   begin
      if rst_SM='1' then
         state_tmp <= "00";
      elsif rising_edge(clk_SM) then
         if state_tmp="10" then        -- se agora esta em 1
            state_tmp <= "00";         -- o prox vai voltar ao zero
         else
            state_tmp <= state_tmp + 1;   -- senao avanca
         end if;
      end if;
   end process;

  state <= state_tmp;

end architecture;
