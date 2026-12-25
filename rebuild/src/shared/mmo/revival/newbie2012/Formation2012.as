// The first 精灵 of the 2012 newbie quest goes into the player's line-up (战术): the game's fights ask
// the formation in use (BattleService.checkCanFight: "你的阵型中没有精灵哦！"), and a new player's
// formation, loaded at the start (2_2_10, read once by the formation service), was empty. The quest
// sets the bag's first 精灵 on the middle cell, as the player would in the 战术 panel
// (IFormationService.setFormPosition: 2_2_14, whose answer updates the client's formation).
package mmo.revival.newbie2012
{
   import flash.events.IEventDispatcher;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.formation.Formation;
   import mmo.interfaces.formation.FormationEvent;
   import mmo.interfaces.formation.IFormationService;
   import mmo.interfaces.pet.data.IPetDataService;
   import mmo.interfaces.pet.data.PetBriefInfo;

   public class Formation2012
   {
      public function Formation2012()
      {
         super();
      }

      /** Sets the first 精灵 in an empty formation in use, then calls `then`. */
      public static function ensureFirstPet(then:Function) : void
      {
         var done:Boolean = false;
         var finish:Function = function(... rest):void
         {
            if(done)
            {
               return;
            }
            done = true;
            if(then != null)
            {
               then();
            }
         };
         try
         {
            var fs:IFormationService = ServiceContainer.getService(IFormationService) as IFormationService;
            var pets:Array = (ServiceContainer.getService(IPetDataService) as IPetDataService).getMyPets();
            var cur:Formation = fs != null ? fs.getCurrentFormation() : null;
            if(fs == null || cur == null || !fs.isCurrentFormationEmpty() || pets == null || pets.length == 0)
            {
               finish();
               return;
            }
            var cells:Array = String(cur.ps || "").split("#");
            while(cells.length < 9)
            {
               cells.push("0");
            }
            cells[4] = String(PetBriefInfo(pets[0]).id);
            var timer:uint;
            var onUpdate:Function = function(e:FormationEvent):void
            {
               IEventDispatcher(fs).removeEventListener(FormationEvent.SERVER_DATA_UPDATE, onUpdate);
               clearTimeout(timer);
               finish();
            };
            IEventDispatcher(fs).addEventListener(FormationEvent.SERVER_DATA_UPDATE, onUpdate);
            timer = setTimeout(function():void
            {
               IEventDispatcher(fs).removeEventListener(FormationEvent.SERVER_DATA_UPDATE, onUpdate);
               finish();
            }, 4000);
            fs.setFormPosition([cur.id], [cells.slice(0, 9).join("#")], [0]);
         }
         catch(e:Error)
         {
            finish();
         }
      }
   }
}
