// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;
   import mmo.common.utils.tips.TipsInfoFocusedBattleEntry;
   import mmo.common.utils.tips.custom.InteractiveBattleTextTips;
   import mmo.interfaces.battleconfig.IBattleConfig;
   import mmo.interfaces.battleconfig.define.EntryDefine;
   import mmo.interfaces.battleconfig.entry.IBattleEntry;
   import mmo.play.globalfunctions.forSvc;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class DownloadFocusedTextTipCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      public function DownloadFocusedTextTipCommand()
      {
         super();
      }
      
      private static function findExclusiveEntries(param1:String, param2:Array) : Array
      {
         var i:int = 0;
         var content:String = null;
         var eDefine:EntryDefine = null;
         var text:String = param1;
         var hasShown:Array = param2;
         var battleConfig:IBattleConfig = forSvc(IBattleConfig);
         var exEntries:Array = [];
         var pattern:RegExp = /\[([^\]]+)\]/g;
         var matches:Array = text.match(pattern);
         if(Boolean(matches) && matches.length > 0)
         {
            i = 0;
            while(i < matches.length)
            {
               content = matches[i].substring(1,matches[i].length - 1);
               eDefine = battleConfig.getEntryDefine(content);
               if(Boolean(eDefine && eDefine.type == 1) && Boolean(exEntries.every(function(param1:IBattleEntry, ... rest):Boolean
               {
                  return param1.name != eDefine.name;
               })) && hasShown.indexOf(eDefine.name) == -1)
               {
                  exEntries.push(eDefine);
               }
               i++;
            }
         }
         return exEntries;
      }
      
      override public function execute(param1:Object) : void
      {
         var info:TipsInfoFocusedBattleEntry;
         var normalResCls:Class;
         var smallResCls:Class;
         var tips:InteractiveBattleTextTips = null;
         var mainEntries:Array = null;
         var allNeedCheck:Array = null;
         var hasShown:Array = null;
         var passWords:Array = null;
         var nextCheck:String = null;
         var exEntries:Array = null;
         var content:Object = param1;
         this._content = content;
         info = content.info as TipsInfoFocusedBattleEntry;
         normalResCls = getDefinitionByName(info.resNormalClassName) as Class;
         if(normalResCls == null)
         {
            throw new Error("No definition for class: " + info.resClassName);
         }
         smallResCls = getDefinitionByName(info.resSmallClassName) as Class;
         if(smallResCls == null)
         {
            throw new Error("No definition for class: " + info.resClassName);
         }
         tips = new InteractiveBattleTextTips();
         if(info.complex)
         {
            mainEntries = [];
            allNeedCheck = [info.desc];
            hasShown = [];
            while(allNeedCheck.length > 0)
            {
               nextCheck = allNeedCheck.shift();
               exEntries = findExclusiveEntries(nextCheck,hasShown);
               exEntries.forEach(function(param1:IBattleEntry, ... rest):void
               {
                  mainEntries.push(param1);
                  hasShown.push(param1.name);
                  allNeedCheck.push(param1.desc);
               });
            }
            passWords = mainEntries.map(function(param1:IBattleEntry, ... rest):String
            {
               return param1.name;
            });
            passWords.push(info.name);
            tips.setAllPassWords(passWords);
            tips.setMain(new normalResCls() as Sprite,info.name,info.desc);
            mainEntries.forEach(function(param1:IBattleEntry, ... rest):void
            {
               tips.addSide(new smallResCls(),param1.name,param1.desc);
            });
         }
         else
         {
            tips.setAllPassWords([info.name]);
            tips.setMain(new smallResCls() as Sprite,info.name,info.desc);
         }
         tips.drawBase();
         this._content.tips = tips;
         info.setTips(tips);
         this.succeed(this._content);
      }
      
      override public function cancel() : void
      {
         this._content = null;
         super.cancel();
      }
   }
}

