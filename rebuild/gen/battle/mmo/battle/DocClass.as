// LATER: decompiled from the live battle/battle.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.battle
{
   import flash.display.Sprite;
   import mmo.battle.avatar.ext.CompileAvatar;
   import mmo.battle.service.BattleService;
   
   [SWF(width="550", height="400", backgroundColor="#ffffff", frameRate="24")]
   public class DocClass extends Sprite
   {
      
      public function DocClass()
      {
         super();
      }
      
      private function compile() : void
      {
         var _loc1_:BattleService = null;
         CompileAvatar.compileMe();
      }
   }
}

