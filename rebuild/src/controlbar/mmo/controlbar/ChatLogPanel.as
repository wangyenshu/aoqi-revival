// REBUILT: the chat record above the bar (the bar's tab ▲ and its ◀ open it): what was said in
// the scenes since the login, newest last. The 2014 record panel is lost; its look is the bar's
// (RECONSTRUCTED).
package mmo.controlbar
{
   import flash.text.TextField;
   import flash.text.TextFormat;
   import mmo.framework.comm.SocketClient;
   import mmo.framework.comm.SocketClientEvent;

   public class ChatLogPanel extends HudPanel
   {
      private static const MAX:int = 60;
      private var lines:Array = [];
      private var text:TextField;

      public function ChatLogPanel()
      {
         super(300, 170, "聊天记录");
         this.text = new TextField();
         this.text.defaultTextFormat = new TextFormat("宋体", 12, 0x4A2A05);
         this.text.wordWrap = true;
         this.text.multiline = true;
         this.text.x = 10;
         this.text.y = 25;
         this.text.width = w - 20;
         this.text.height = h - 32;
         addChild(this.text);
         SocketClient.instance.addEventListener(SocketClientEvent.onPublicMessage, this.onTalk);
      }

      private function onTalk(e:SocketClientEvent) : void
      {
         var who:String = "";
         try
         {
            var u:* = e.params.sender;
            who = u.getVariable("nn") != null ? String(u.getVariable("nn")) : String(u.getName());
         }
         catch(err:Error)
         {
         }
         var said:String = e.params.message != null ? String(e.params.message) : "";
         if(said == "")
         {
            return;
         }
         this.add(who, said);
      }

      public function add(who:String, said:String) : void
      {
         this.lines.push(who + "：" + said);
         if(this.lines.length > MAX)
         {
            this.lines.shift();
         }
         this.text.text = this.lines.join("\n");
         this.text.scrollV = this.text.maxScrollV;
      }
   }
}
