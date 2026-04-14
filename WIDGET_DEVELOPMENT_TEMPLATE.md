# Widget Development Template

**Fill out this template completely with your widget-specific details before starting development.**

## Quick Start

1. **Fill out all `{PLACEHOLDER}` values below** with your specific widget requirements
2. **Create implementation plan** using `WIDGET_IMPLEMENTATION_PLAN_TEMPLATE.md`
3. **Follow development process** in `WIDGET_DEVELOPMENT_WORKFLOW.md`

---

# Widget Development Request

Create a new Tomorrow.io Platform widget called "{WIDGET_NAME}" that {WIDGET_DESCRIPTION - 1-2 sentences describing primary function and user benefit}.

## Design Reference

**Figma Design:** {FIGMA_LINK_OR_DESCRIPTION}

### Design Implementation Guidelines
- Follow the Figma design specifications exactly for layout, spacing, and visual hierarchy
- **Reference Figma widget breakpoints**: Small (<360px), Medium (360-459px), Large (≥460px)
- Implement responsive behavior as shown in different Figma container size breakpoints
- Match typography, color usage, and iconography from the design
- Pay attention to interaction states (hover, focus, active) if specified in Figma

## Widget Requirements

### Core Functionality
- {LIST_CORE_FEATURES}
- {SPECIFY_USER_INTERACTIONS}
- {DATA_SOURCES_AND_APIS}
- {SPECIFIC_BEHAVIORS}

### UI & Layout
- {UI_LAYOUT_DESCRIPTION}
- {RESPONSIVE_BEHAVIOR}
- {VISUAL_DESIGN_REQUIREMENTS}

### External Integrations Required

**Essential APIs:**
- [ ] Tomorrow.io Weather API (access via `sdk.host.getAccessToken()`)

**Map/Location APIs (if needed):**
- [ ] Google Maps API (access via `sdk.host.getGoogleMapsApiKey()`) - For location search/geocoding
- [ ] Mapbox GL JS (access via `sdk.host.getMapboxAccessToken()`) - For interactive maps

**Advanced Features (implement in Phase 2 if needed):**
- [ ] MDS Metadata Service → See `WIDGET_API_INTEGRATIONS.md#mds-integration`
- [ ] Accounts API for user settings → See `WIDGET_API_INTEGRATIONS.md#accounts-api`
- [ ] Effective Features API for licensing → See `WIDGET_API_INTEGRATIONS.md#features-api`
- [ ] User timezone support → See `WIDGET_API_INTEGRATIONS.md#timezone-support`

### Host Capabilities

Widgets must implement host capabilities to integrate with the Platform. **Do not hardcode these** - use MCP tools to discover the current requirements.

**Prerequisites:** MCP tools require npm authentication. Run `npm install` first, then enable the MCP server in Cursor (see README.md for details).

**Checklist:**
- [ ] Ran `npm install` to configure npm authentication
- [ ] Enabled "mcp-widgets-dev" MCP server in Cursor settings
- [ ] Listed all host capabilities using MCP
- [ ] Implemented all `required` capabilities
- [ ] Reviewed and considered `optional` capabilities for enhanced functionality

## Development Guidelines

### Critical Success Factors
- Set widget name in package.json "name" field
- Follow Figma design specifications exactly
- Use container-based responsive design (NOT screen-based)
- Let errors bubble up to widget container (don't handle internally)
- Use climacell design system components and variables

### Development Constraints
- NEVER modify `index.jsx`
- NEVER use screen-based breakpoints for responsiveness
- NEVER implement error handling components
- See `WIDGET_DEVELOPMENT_WORKFLOW.md` for complete development guidelines

## Acceptance Criteria (Priority Order)

**🔴 Critical (Must Work):**
- [ ] Widget displays correctly in Sandbox without errors
- [ ] Core functionality works as specified
- [ ] Data fetching and display works correctly
- [ ] Responsive design works within all container sizes
- [ ] Errors are properly thrown to container

**🟡 Important (Should Work):**
- [ ] Design closely matches Figma specifications
- [ ] Styling follows climacell design system
- [ ] Loading states provide user feedback
- [ ] Code is well-structured and documented

**🟢 Nice-to-Have (Polish):**
- [ ] Pixel-perfect Figma implementation
- [ ] Interactive states match design intentions
- [ ] Optimized performance and animations

## Additional Context
{ADD_ANY_SPECIFIC_REQUIREMENTS_OR_CONSTRAINTS}

---

## Next Steps After Completing This Template

1. **Create implementation plan** using `WIDGET_IMPLEMENTATION_PLAN_TEMPLATE.md` and wait for approval
2. **Follow development workflow** in `WIDGET_DEVELOPMENT_WORKFLOW.md`
3. **Reference specialized guides** as needed:
   - `WIDGET_TECHNICAL_SETUP.md` - Dependencies, project structure, code architecture
   - `WIDGET_STYLING_GUIDE.md` - CSS, responsive design, climacell design system  
   - use builders api discovery mcp tool to search for relevant API endpoints
   - `docs/` folder - Specialized feature guides (user settings, timezone, etc.) 
