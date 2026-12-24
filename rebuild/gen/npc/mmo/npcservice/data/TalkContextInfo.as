// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.data
{
   public class TalkContextInfo extends TalkInfoBase
   {
      
      private var _npcId:int;
      
      private var _iconId:int;
      
      private var _nextXml:XML;
      
      private var _choiceArr:Array;
      
      public function TalkContextInfo(param1:XML, param2:int = 1, param3:XMLList = null)
      {
         var _loc5_:XML = null;
         var _loc6_:XML = null;
         var _loc7_:XML = null;
         super(param1);
         this._npcId = param1.@npcId != undefined ? int(param1.@npcId) : -1;
         this._iconId = param1.@iconId != undefined ? int(param1.@iconId) : param2;
         var _loc4_:XMLList = param1.context;
         if(_loc4_.length() >= 2)
         {
            throw new Error("context 大于2!");
         }
         if(_loc4_.length() == 0)
         {
            this._nextXml = null;
         }
         else
         {
            for each(_loc6_ in _loc4_)
            {
               this._nextXml = _loc6_;
            }
         }
         this._choiceArr = [];
         for each(_loc5_ in param1.choice)
         {
            this._choiceArr.push(new TalkChoiceInfo(_loc5_));
         }
         if(param3 != null)
         {
            for each(_loc7_ in param3.choice)
            {
               this._choiceArr.push(new TalkChoiceInfo(_loc7_));
            }
         }
      }
      
      public function get nextXml() : XML
      {
         return this._nextXml;
      }
      
      public function get iconId() : int
      {
         return this._iconId;
      }
      
      public function get npcId() : int
      {
         return this._npcId;
      }
      
      public function get choiceArr() : Array
      {
         return this._choiceArr;
      }
   }
}

