# Integrate positional voice into your game

Natter can place other players’ voices around you in headphones. Distance makes a voice quieter and more muffled. Your game supplies player IDs, positions and facing. Players keep using their normal Natter voice channel. The integration needs Natter 3.25.0 or later on the desktop client and server for automatic matching.

## Get the SDK

Download [Natter Developer SDK, API 1](https://github.com/daneleo35/Natter/releases/latest/download/Natter-Developer-SDK-API-1.zip) and open the Game Listener adapter examples. The SDK includes C# and C++ clients. The automatic discovery example uses .NET 8 on Windows. A C++ game can launch the Windows discovery helper alongside the game or use the C++ adapter for manual pairing.

## Set up automatic discovery on Windows

1. Add `NatterGameDiscovery.cs` and `NatterGameClient.cs` to your .NET 8 adapter. Start it with the game. Give it a stable game ID such as `com.studio.game` and the game’s display name.
2. Call `Refresh()` about once a second while the game runs. Natter shows the game to the player and offers **Enable for this session**. After the player agrees, `Refresh()` supplies the local endpoint. Create a `NatterGameClient` for that endpoint. If the endpoint changes, recreate the client.
3. Call `ReadStateAsync()` about once a second. Wait for `Connected` and `IdentityMatching`. Pass the room from this state and your own stable match ID to `MatchKey(state.Room, matchId)`. Every copy of the game in the same match must use the same match ID. Natter gets the room from the active voice connection.
4. Call `SendIdentifiedAsync()` about five to seven times a second. Supply the match key, the local player’s positive integer ID and pose, and the IDs and positions of up to 63 active peers. Player IDs must match across clients within the match. Use metres, +Y as north and clockwise yaw in degrees. Adapt your engine’s coordinates before sending.
5. Stop sending when the player leaves the match or the session grant ends. Dispose of the discovery helper when the game exits.

Keep the endpoint on the player’s machine. Use stable game-issued IDs, including for players who connect to Natter as guests. Natter maps opted-in players within the current voice room and match. Anyone it cannot match keeps their normal voice mix.

## Pair an adapter manually

Enable **Game Listener** in Natter's Plugin Manager, join a voice channel and choose **Pair game adapter**. Use the displayed loopback URL as `NATTER_GAME_URL` when running the C# or Windows C++ examples. Read the roster and map game players to their Natter member IDs. Use `SendCurrentAsync` in C# or `send_current` in C++ to send poses for the current channel. The C++ example uses C++17, nlohmann/json and WinHTTP. The header also supports a game-provided transport.

## Test with two players

Join the same Natter voice channel and the same game match on two machines. Enable positional voice on both. Walk apart to check volume and muffling, then turn in place to check that placement follows each listener’s facing. Leave the match or turn off the integration to return to the ordinary voice mix.
