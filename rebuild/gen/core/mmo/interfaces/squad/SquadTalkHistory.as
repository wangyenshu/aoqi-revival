// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.squad
{
   public class SquadTalkHistory
   {
      
      private static var _instance:SquadTalkHistory;
      
      private var msgArr:Array = [];
      
      public function SquadTalkHistory()
      {
         super();
      }
      
      public static function get instance() : SquadTalkHistory
      {
         if(_instance == null)
         {
            _instance = new SquadTalkHistory();
         }
         return _instance;
      }
      
      public function saveMsg(param1:Array) : void
      {
         this.msgArr = param1;
      }
      
      public function get historyMsgArr() : Array
      {
         return this.msgArr;
      }
      
      public function addMsg(param1:Object) : void
      {
         this.msgArr.push(param1);
      }
   }
}

