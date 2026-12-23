// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.scenetalk
{
   public class TalkMessage
   {
      
      private var _sender:String;
      
      private var _content:String;
      
      public function TalkMessage(param1:String, param2:String)
      {
         super();
         this._sender = param1;
         this._content = param2;
      }
      
      public function get sender() : String
      {
         return this._sender;
      }
      
      public function get content() : String
      {
         return this._content;
      }
   }
}

