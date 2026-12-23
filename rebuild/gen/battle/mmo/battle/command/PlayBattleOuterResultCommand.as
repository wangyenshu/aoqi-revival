// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.command
{
   import mmo.battle.command.playbattle.DisposeBattlefieldCommand;
   import mmo.battle.command.playbattle.DownloadBattleOuterResultCommand;
   import mmo.battle.command.playbattle.NotifyGainCoolPetStoneCommand;
   import mmo.battle.command.playbattle.NotifyResultCommand;
   import mmo.battle.command.playbattle.NotifyRidingHungryCommand;
   import mmo.battle.command.playbattle.PickCaughtPetCommand;
   
   public class PlayBattleOuterResultCommand extends BattleCommand
   {
      
      public function PlayBattleOuterResultCommand()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         this.addSubCommand(DownloadBattleOuterResultCommand);
         this.addResultCommands();
         this.addSubCommand(NotifyGainCoolPetStoneCommand);
         this.addSubCommand(DisposeBattlefieldCommand);
      }
      
      protected function addResultCommands() : void
      {
         this.addSubCommand(PickCaughtPetCommand);
         this.addSubCommand(NotifyRidingHungryCommand);
         this.addSubCommand(NotifyResultCommand);
      }
   }
}

