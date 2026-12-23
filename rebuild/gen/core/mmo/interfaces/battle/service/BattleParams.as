// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.battle.service
{
   import flash.geom.Point;
   
   public class BattleParams
   {
      
      public var injectionBeforeStartBattleFlow:Function = null;
      
      public var injectionWhenSpecSkillNum:Function = null;
      
      public var fixedMeToLeft:Boolean = false;
      
      public var hasRoundNum:Boolean = false;
      
      public var hasMissNum:Boolean = false;
      
      public var hasBlockNum:Boolean = false;
      
      public var hasCriticalNum:Boolean = false;
      
      public var roundNumUIPoint:Point = new Point(422.9,92.8);
      
      public var missNumUIPoint:Point = new Point(383.4,55.8);
      
      public var blockNumUIPoint:Point = new Point(383.4,55.8);
      
      public var criticalNumUIPoint:Point = new Point(383.4,55.8);
      
      public function BattleParams()
      {
         super();
      }
   }
}

