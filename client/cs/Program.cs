namespace TabKeeper.Client
{
    internal static class Program
    {
        /// <summary>
        /// The main entry point for the TabKeeper Windows client.
        /// Initializes global application settings, checks whether the user is
        /// already logged in, and if not, prompts for login before launching the main UI.
        /// </summary>
        [STAThread]
        static void Main()
        {

            // Initializes application-wide settings such as high DPI, default fonts, and styles.
            // See: https://aka.ms/applicationconfiguration
            ApplicationConfiguration.Initialize();

            // Check if a user is already logged in (e.g., session file, saved credentials, or in-memory user object).
            // In TabKeeper, this could mean verifying if the user has a valid session token from the secure PHP API.
            if (!IsUserLoggedIn())
            {
                // Show the login form as a modal dialog.
                // This blocks the MainForm from opening until the user logs in successfully.
                using var login = new LoginForm();

                // If the login form does not return DialogResult.OK (e.g., canceled or failed login),
                // the application will terminate immediately.
                if (login.ShowDialog() != DialogResult.OK)
                {
                    return; // Exit the application without starting MainForm
                }
            }

            // At this point, the user is either already logged in or just logged in successfully.
            // Launch the main TabKeeper interface.
            Application.Run(new MainForm());
        }

        /// <summary>
        /// Determines whether a user is currently logged in.
        /// For TabKeeper, this could involve:
        /// - Checking a locally stored session token or user object.
        /// - Calling the API to validate the token.
        /// - Reading an encrypted settings file containing login state.
        /// 
        /// Currently returns false as a placeholder (meaning "not logged in").
        /// </summary>
        static bool IsUserLoggedIn()
        {
            return false; // Placeholder until real login check is implemented
        }
    }
}