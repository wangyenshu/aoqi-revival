// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle.command
{
   import mmo.battle.command.attack.common.AfterSequentialAttackCommand;
   import mmo.battle.command.attack.common.BeforeSequentialAttackCommand;
   import mmo.battle.command.attack.common.ShowSkillNameCommand;
   import mmo.battle.command.attack.remote.PlayRemoteActionCommandSimpleRes;
   import mmo.battle.command.attack.remote.RecoverActionCommand;
   import mmo.battle.command.attack.summon.PlaySummonEffectCommand;
   import mmo.interfaces.battle.command.IBattleCommand;
   
   public class SummonCommandSimpleRes extends BattleCommand implements IBattleCommand
   {
      
      public function SummonCommandSimpleRes()
      {
         super();
      }
      
      override protected function initializeMacroCommand() : void
      {
         addSubCommand(BeforeSequentialAttackCommand);
         addSubCommand(ShowSkillNameCommand);
         addParallelSubCommand([PlayRemoteActionCommandSimpleRes,PlaySummonEffectCommand]);
         addSubCommand(RecoverActionCommand);
         addSubCommand(AfterSequentialAttackCommand);
         super.initializeMacroCommand();
      }
   }
}

