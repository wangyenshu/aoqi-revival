// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.ride
{
   import mmo.interfaces.avatar.ActionInfo;
   
   public class PlayerActionMap
   {
      
      private static var _actionMap:Object = {};
      
      _actionMap[ActionInfo.ddzr] = ActionInfo.ddzr;
      _actionMap[ActionInfo.uuzr] = ActionInfo.uuzr;
      _actionMap[ActionInfo.ldzr] = ActionInfo.ldzr;
      _actionMap[ActionInfo.rdzr] = ActionInfo.ldzr;
      _actionMap[ActionInfo.llzr] = ActionInfo.llzr;
      _actionMap[ActionInfo.rrzr] = ActionInfo.llzr;
      _actionMap[ActionInfo.luzr] = ActionInfo.luzr;
      _actionMap[ActionInfo.ruzr] = ActionInfo.luzr;
      _actionMap[ActionInfo.ddwr] = ActionInfo.ddzr;
      _actionMap[ActionInfo.uuwr] = ActionInfo.uuzr;
      _actionMap[ActionInfo.ldwr] = ActionInfo.ldzr;
      _actionMap[ActionInfo.rdwr] = ActionInfo.ldzr;
      _actionMap[ActionInfo.llwr] = ActionInfo.llzr;
      _actionMap[ActionInfo.rrwr] = ActionInfo.llzr;
      _actionMap[ActionInfo.luwr] = ActionInfo.luzr;
      _actionMap[ActionInfo.ruwr] = ActionInfo.luzr;
      _actionMap[ActionInfo.ddsr] = ActionInfo.ddsr;
      _actionMap[ActionInfo.uusr] = ActionInfo.uusr;
      _actionMap[ActionInfo.ldsr] = ActionInfo.ldsr;
      _actionMap[ActionInfo.rdsr] = ActionInfo.rdsr;
      _actionMap[ActionInfo.lusr] = ActionInfo.lusr;
      _actionMap[ActionInfo.rusr] = ActionInfo.rusr;
      
      public function PlayerActionMap()
      {
         super();
      }
      
      public static function getPlayerAction(param1:String) : String
      {
         return _actionMap[param1];
      }
   }
}

