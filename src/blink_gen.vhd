library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity blink_gen is

  generic (M : integer := 100000000);
  
  Port (
  
    clk        : in  std_logic;
    reset      : in  std_logic;
    slow_blink : out std_logic;
    fast_blink : out std_logic
    
  );
  
end blink_gen;

architecture arch of blink_gen is             --we really only care about our slow_reg signal toggling, but we use a counter to decide when it toggles, for our slow blink at every 0.5 sec and for our fast blink every 0.125 sec

  signal slow_cnt : unsigned(25 downto 0);
  signal fast_cnt : unsigned(23 downto 0);
  signal slow_reg : std_logic;
  signal fast_reg : std_logic;

begin

  process(clk, reset)
  
  begin
  
    if reset = '1' then                        --our counter and toggle signal start at zero, when the count reaches its limit, our counter counts up and our toggle signal toggles
    
      slow_cnt <= (others => '0');
      fast_cnt <= (others => '0');
      slow_reg <= '0';                          
      fast_reg <= '0';

    elsif rising_edge(clk) then

      -- slow blink: toggle every 0.5 sec
      
      if slow_cnt = M/2 - 1 then                --as soon as our counter reaches 50 million count, our counter wraps up and our slow_reg signal toggles (changes state from 0 to 1 and vice versa)
      
        slow_cnt <= (others => '0');
        slow_reg <= not slow_reg;              --our slow_reg signal toggles every 0.5 sec, starting from 0 to 1 to 0 to 1 and so on
        
      else
      
        slow_cnt <= slow_cnt + 1;              --counter increments every half a sec
        
      end if;

      -- fast blink: toggle every 0.125 sec
      
      if fast_cnt = M/8 - 1 then               --as sson as our counter reaches 12.5 million count, our counter wraps up and our fast_reg signal toggles (changes state from 0 to 1 and vice versa)
      
        fast_cnt <= (others => '0');
        fast_reg <= not fast_reg;              --our fast_reg signal toggles every 0.125 sec, starting from 0 to 1 to 0 to 1 and so on
        
      else
      
        fast_cnt <= fast_cnt + 1;              --counter increments every one fourth a sec
        
      end if;
    end if;
  end process;

  slow_blink <= slow_reg;                      --our toggle signals are fed into our output ports which will later be 
  fast_blink <= fast_reg;

end arch;