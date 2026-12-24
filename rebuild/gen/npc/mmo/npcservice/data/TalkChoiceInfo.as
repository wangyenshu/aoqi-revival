// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.data
{
   public class TalkChoiceInfo extends TalkInfoBase
   {
      
      private var _type:int;
      
      private var _nextXml:XML;
      
      public function TalkChoiceInfo(param1:XML)
      {
         var _loc3_:XML = null;
         super(param1);
         this._type = param1.@type != undefined ? int(param1.@type) : 1;
         var _loc2_:XMLList = param1.context;
         if(_loc2_.length() >= 2)
         {
            throw new Error("context 大于2!");
         }
         if(_loc2_.length() == 0)
         {
            this._nextXml = null;
         }
         else
         {
            for each(_loc3_ in _loc2_)
            {
               this._nextXml = _loc3_;
            }
         }
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function get nextXml() : XML
      {
         return this._nextXml;
      }
   }
}

