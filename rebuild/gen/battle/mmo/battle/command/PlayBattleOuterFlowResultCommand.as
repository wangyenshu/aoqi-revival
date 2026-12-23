// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.command
{
   import mmo.battle.command.playbattle.NotifyRidingHungryCommand;
   
   public class PlayBattleOuterFlowResultCommand extends PlayBattleOuterResultCommand
   {
      
      public function PlayBattleOuterFlowResultCommand()
      {
         super();
      }
      
      override protected function addResultCommands() : void
      {
         this.addSubCommand(NotifyRidingHungryCommand);
      }
   }
}

